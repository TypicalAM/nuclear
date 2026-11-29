# Nuclear

My customized Fedora Atomic image specially crafted for my needs.

```sh
sudo just build
sudo just build-qcow2
sudo just run-vm-qcow2
```

# TODO

- [ ] Much better README
- [ ] Dockerhub availability
- [-] Automatic after snapper - used btrfs-assistant with default settings
- [-] Secure boot (N/A)
- [x] Skel with dotfiles (maybe chezmoi?)
- [x] uki
- [x] h264 - vlc & firefox
- [x] Testing on sencond machine
- [x] U2F with polkit
- [x] Looking glass client
- [x] Enable na supergfxctl
- [x] Refind update
- [x] Nvidia specialization image with VFIO configs ready
- [x] Guesthouse (GPU-PV for KVM) in the nvidia image
