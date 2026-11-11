(define-module (raynet-guix home-services herdr-core)
  #:use-module (gnu services)
  #:use-module (gnu home services)
  #:use-module (gnu home services shepherd)
  #:use-module (guix gexp)
  #:export (home-herdr-core-service-type))

;; herdr-core (`hc`) is the runtime Herdr Mobile talks to. It is not packaged in Guix;
;; non-guix-packages.sh installs it to ~/.local/bin. `server start` forks the daemon
;; (`herdr-core serve`) and returns, so this is a one-shot-style service whose stop
;; action asks the core to stop. Without a systemd user manager the core ends with
;; whatever started it, so keep it started from Shepherd rather than from a shell.
(define (herdr-core-services _)
  (list
   (shepherd-service
    (provision '(herdr-core))
    (documentation "Run the herdr-core daemon (Herdr Mobile backend) from the user session.")
    (requirement '())
    (start #~(lambda _
               (let* ((home (getenv "HOME"))
                      (bin (string-append home "/.local/bin/herdr-core")))
                 (if (file-exists? bin)
                     (zero? (system* bin "server" "start"))
                     (begin
                       (format #t "herdr-core is not installed yet; run make reconfigure-home~%")
                       #f)))))
    (stop #~(lambda _
              (let ((bin (string-append (getenv "HOME") "/.local/bin/herdr-core")))
                (and (file-exists? bin)
                     (system* bin "server" "stop"))
                #f)))
    (respawn? #f))))

(define home-herdr-core-service-type
  (service-type
   (name 'home-herdr-core)
   (description "Start herdr-core for Herdr Mobile when the user session starts.")
   (extensions
    (list (service-extension home-shepherd-service-type herdr-core-services)))
   (default-value #f)))
