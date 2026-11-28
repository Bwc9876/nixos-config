{
  config,
  lib,
  ...
}: {
  options.cow.albedo.enable = lib.mkEnableOption "Albedo + customizations";

  config = lib.mkIf config.cow.albedo.enable {
    cow.imperm.keep = [".albedo"];

    programs.albedo.enable = true;
    services.albedo = {
      enable = true;
      settings = {
        config.active = "local";
        config.providers.local = {
          extension = "openai";
          baseUrl = "http://127.0.0.1:1167/v1";
          protocol = "chat_completions";
          model = "wtv";
          apiKey = "none";
        };
        extensions.enabled.mcp = true;
        extensions.subagents.maxOpenChildren = 8;
        picker.thinking = true;
      };
    };
  };
}
