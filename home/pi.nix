{inputs, ...}: {
  imports = [inputs.pi.homeModules.default];

  programs.pi.coding-agent = {
    enable = true;

    # `settings` di-merge ke ~/.pi/agent/settings.json; nilai yang tidak
    # dideklarasikan (login, state) tidak ditimpa. Pi memasang Pi packages dari
    # npm sendiri saat start, jadi daftar di bawah ini yang deklaratif.
    # Pin versi persis (@x.y.z) supaya pi tidak mengecek registry tiap start.
    settings = {
      # packages = [
      #   "npm:@scope/nama-extension@1.0.0"
      # ];
    };

    # Extension lokal (.ts) / skills / rules juga bisa di sini:
    # extensions = [ ./extensions/foo.ts ];
    # skills = [ ./skills/bar ];
  };
}
