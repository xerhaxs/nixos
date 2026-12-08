{
  lib,
  python3,
  src,
  writeShellApplication,
}:

let
  python = python3.withPackages (
    ps: with ps; [
      html2text
      html5lib
      psutil
      python-dateutil
      pytz
      requests
    ]
  );
in
# A single script without packaging metadata; it keeps cookies, token and manifest in the working
# directory.
(writeShellApplication {
  name = "gogrepoc";
  text = ''
    exec ${python.interpreter} ${src}/gogrepoc.py "$@"
  '';
}).overrideAttrs
  {
    meta = {
      description = "Download and update the GOG games of an account";
      homepage = "https://github.com/Kalanyr/gogrepoc";
      license = lib.licenses.gpl3Only;
      mainProgram = "gogrepoc";
    };
  }
