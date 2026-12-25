(define-module (raynet-guix home-services games)
  #:use-module (gnu)
  #:use-module (guix)
  #:use-module (guix gexp)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu packages games)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu home services)
  #:use-module (guix utils)
  #:use-module (nongnu packages game-client)
  )

(define (home-games-profile-service config)
  (list
    steam
    heroic
    mesa
    vulkan-loader
    mesa-utils
    vulkan-tools
  ))

(define-public home-games-service-type
  (service-type (name 'home-games)
                (description "Packages and configuration for Steam and Heroic Games Launcher (Epic/GOG/Amazon).")
                (extensions
                 (list (service-extension
                        home-profile-service-type
                        home-games-profile-service)
                       (service-extension
                        home-files-service-type
                        (lambda (config)
                          (let ((heroic-wrapper
                                 (computed-file "heroic-wrapper"
                                                (with-imported-modules '((guix build utils))
                                                  #~(begin
                                                      (use-modules (guix build utils))
                                                      (let ((port (open-output-file #$output)))
                                                        (display "#!/bin/sh
# for korean input
export XMODIFIERS=@im=fcitx
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export SDL_IM_MODULE=fcitx
export LANG=ko_KR.UTF-8

# Clear Guile load path variables to avoid version/bytecode mismatch on the host
unset GUILE_LOAD_PATH
unset GUILE_LOAD_COMPILED_PATH

# Share the host's locale data with the container.
export GUIX_SANDBOX_EXTRA_SHARES=\"/run/current-system/locale=/usr/lib/locale${GUIX_SANDBOX_EXTRA_SHARES:+:$GUIX_SANDBOX_EXTRA_SHARES}\"

# Use the absolute path to the profile's heroic to avoid recursion
exec \"$HOME/.guix-home/profile/bin/heroic\" \"$@\"
" port)
                                                        (close-port port))
                                                      (chmod #$output #o555)))))
                                (heroic-icon
                                 (file-append heroic "/share/icons/hicolor/256x256/apps/heroic.png")))
                            `((".local/bin/steam"
                               ,(computed-file "steam-wrapper"
                                               (with-imported-modules '((guix build utils))
                                                 #~(begin
                                                     (use-modules (guix build utils))
                                                     (let ((port (open-output-file #$output)))
                                                       (display "#!/bin/sh
# for korean input
export XMODIFIERS=@im=fcitx
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export SDL_IM_MODULE=fcitx
export LANG=ko_KR.UTF-8

# Clear Guile load path variables to avoid version/bytecode mismatch on the host
unset GUILE_LOAD_PATH
unset GUILE_LOAD_COMPILED_PATH

# Share the host's locale data with the container.
# The nonguix steam wrapper sets GUIX_LOCPATH=/usr/lib/locale inside the container.
export GUIX_SANDBOX_EXTRA_SHARES=\"/run/current-system/locale=/usr/lib/locale${GUIX_SANDBOX_EXTRA_SHARES:+:$GUIX_SANDBOX_EXTRA_SHARES}\"

export LD_LIBRARY_PATH=\"$HOME/guix-system/env/profile/lib:$HOME/.guix-profile/lib:$HOME/.guix-profiles/orka-extra/lib:$LD_LIBRARY_PATH\"
# Use the absolute path to the profile's steam to avoid recursion
exec \"$HOME/.guix-home/profile/bin/steam\" \"$@\"
" port)
                                                       (close-port port))
                                                     (chmod #$output #o555)))))
                              (".local/bin/heroic" ,heroic-wrapper)
                              (".local/share/icons/hicolor/256x256/apps/heroic.png" ,heroic-icon)
                              (".local/share/applications/heroic.desktop"
                               ,(computed-file "heroic.desktop"
                                               #~(begin
                                                   (call-with-output-file #$output
                                                     (lambda (port)
                                                       (format port "[Desktop Entry]
Name=Heroic Games Launcher
Comment=An Open Source Launcher for GOG, Epic Games and Amazon Games
Comment[ko]=Epic Games, GOG, Amazon Games 오픈소스 런처
Exec=~a %U
Icon=~a
Terminal=false
Type=Application
StartupWMClass=Heroic
MimeType=x-scheme-handler/heroic;
Categories=Game;
Keywords=Epic;Epic Games;GOG;Amazon;Games;에픽;에픽게임즈;
" #$heroic-wrapper #$heroic-icon))))))))))))
                (default-value #f)))
