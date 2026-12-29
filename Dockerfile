FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm-256color

# Layer 1: OS toolchain (Clang, LLDB, clangd, ripgrep, tmux, latest stable Neovim)
COPY scripts/install-deps.sh /tmp/install-deps.sh
RUN chmod +x /tmp/install-deps.sh && /tmp/install-deps.sh && rm /tmp/install-deps.sh

# Create non-root developer user matching a typical workstation
RUN useradd -m -s /bin/bash dev
USER dev
WORKDIR /home/dev

# Layer 2: Neovim & tmux configuration
COPY --chown=dev:dev . /home/dev/.config/nvim
COPY --chown=dev:dev .tmux.conf /home/dev/.tmux.conf

# Bootstrap plugins, Treesitter parsers, and Mason tools synchronously at build time
RUN nvim --headless "+Lazy! sync" +qa && \
    nvim --headless -c "lua require('nvim-treesitter').install({ 'c', 'cpp', 'lua', 'vim', 'vimdoc', 'bash', 'markdown' }):wait(300000)" +qa && \
    nvim --headless "+MasonToolsInstallSync" +qa

# Prepare a sample C++ workspace for quick testing
RUN mkdir -p /home/dev/workspace
COPY --chown=dev:dev .clangd /home/dev/workspace/.clangd
RUN printf '#include <iostream>\n#include <vector>\n\nint main() {\n    std::vector<int> nums = {1, 2, 3, 4, 5};\n    int sum = 0;\n    for (int x : nums) {\n        sum += x;\n    }\n    std::cout << "Sum = " << sum << "\\n";\n    return 0;\n}\n' > /home/dev/workspace/main.cpp

WORKDIR /home/dev/workspace
CMD ["bash"]
