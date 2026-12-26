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

# Layer 2: Neovim configuration
COPY --chown=dev:dev . /home/dev/.config/nvim

# Bootstrap plugins headlessly so first launch is instant
RUN nvim --headless "+Lazy! sync" +qa

# Prepare a sample C++ workspace for quick testing
RUN mkdir -p /home/dev/workspace
COPY --chown=dev:dev .clangd /home/dev/workspace/.clangd
RUN cat <<'EOF' > /home/dev/workspace/main.cpp
#include <iostream>
#include <vector>

int main() {
    std::vector<int> nums = {1, 2, 3, 4, 5};
    int sum = 0;
    for (int x : nums) {
        sum += x;
    }
    std::cout << "Sum = " << sum << "\n";
    return 0;
}
EOF

WORKDIR /home/dev/workspace
CMD ["bash"]
