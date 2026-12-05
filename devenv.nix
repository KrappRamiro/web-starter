{ pkgs, ... }:

# Environment for working on the template itself: render it, run the
# rendered site's checks, lint workflows, and run the state bootstrap.
{
  packages = with pkgs; [
    nodejs_24
    copier
    actionlint
  ];

  env = {
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };

  languages.opentofu.enable = true;
}
