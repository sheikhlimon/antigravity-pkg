pkgname=antigravity
pkgver=1.11.3
pkgrel=7
options=(!strip)
arch=('x86_64')
url="https://antigravity.google/"
license=('custom')
depends=('gcc-libs' 'gtk3' 'libxtst' 'libxss' 'nss' 'alsa-lib' 'libnotify' 'libappindicator-gtk3')
makedepends=('zip')
source=("https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/1.11.3-6583016683339776/linux-x64/Antigravity.tar.gz")
sha256sums=('025da512f9799a7154e2cc75bc0908201382c1acf2e8378f9da235cb84a5615b')

package() {
  # Install program into /opt
  install -d "$pkgdir/opt/$pkgname"
  cp -r "$srcdir/Antigravity"/* "$pkgdir/opt/$pkgname/"

  # Symlink to /usr/bin (standard location, not /usr/local/bin)
  install -d "$pkgdir/usr/bin"
  ln -s "/opt/$pkgname/antigravity" "$pkgdir/usr/bin/antigravity"

  # Install desktop entry
  install -d "$pkgdir/usr/share/applications"
  cat > "$pkgdir/usr/share/applications/antigravity.desktop" << EOF
[Desktop Entry]
Name=Antigravity
Comment=The Antigravity Editor
GenericName=Text Editor
Exec=/opt/$pkgname/antigravity --enable-features=UseOzonePlatform --ozone-platform=wayland %F
Icon=antigravity
Type=Application
StartupNotify=true
StartupWMClass=antigravity
Categories=IDE;Development;TextEditor;
MimeType=text/plain;inode/directory;application/x-code-workspace;
Actions=new-empty-window;
Keywords=vscode;

[Desktop Action new-empty-window]
Name=New Empty Window
Exec=/opt/$pkgname/antigravity --new-window %F
Icon=antigravity
EOF

  # Install app icon
  install -d "$pkgdir/usr/share/pixmaps"
  cp "$srcdir/Antigravity/resources/app/resources/linux/code.png" "$pkgdir/usr/share/pixmaps/antigravity.png"
  
  # Also install icon in hicolor theme for better integration
  install -d "$pkgdir/usr/share/icons/hicolor/512x512/apps"
  cp "$srcdir/Antigravity/resources/app/resources/linux/code.png" "$pkgdir/usr/share/icons/hicolor/512x512/apps/antigravity.png"
  
  # Install completions if available
  install -d "$pkgdir/usr/share/bash-completion/completions"
  install -m644 "$srcdir/Antigravity/resources/completions/bash/antigravity" "$pkgdir/usr/share/bash-completion/completions/antigravity" 2>/dev/null || true
  
  install -d "$pkgdir/usr/share/zsh/site-functions"
  install -m644 "$srcdir/Antigravity/resources/completions/zsh/_antigravity" "$pkgdir/usr/share/zsh/site-functions/_antigravity" 2>/dev/null || true
}

