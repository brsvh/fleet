{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArg
    getExe
    literalExpression
    mkDefault
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    optionalString
    types
    ;

  cfg = config.programs.antigravity-hub;

  upstreamDesktopHostDir = "${config.home.homeDirectory}/.agy-desktop-host";
  upstreamGeminiDir = "${config.home.homeDirectory}/.gemini";

  redirectDesktopHostDir =
    cfg.enable
    && cfg.desktopHostDir != upstreamDesktopHostDir;

  redirectGeminiDir =
    cfg.enable && cfg.geminiDir != upstreamGeminiDir;

  patchAsarScript = pkgs.writeText "patch-antigravity-hub-asar.py" ''
    import hashlib
    import json
    import struct
    import sys

    src_path, dst_path = sys.argv[1], sys.argv[2]

    with open(src_path, "rb") as f:
        header = f.read(16)
        magic, header_size, _, json_size = struct.unpack("<IIII", header)
        assert magic == 4, f"Unexpected ASAR magic: {magic}"
        meta = json.loads(f.read(json_size).decode("utf-8"))
        data_offset = 8 + header_size

        entries = []

        def collect(node, prefix=""):
            for name, info in node.get("files", {}).items():
                rel = f"{prefix}/{name}" if prefix else name
                if "files" in info:
                    collect(info, rel)
                elif not info.get("unpacked"):
                    entries.append((rel, info))

        collect(meta)

        payloads = {}
        for rel, info in entries:
            f.seek(data_offset + int(info["offset"]))
            payloads[rel] = f.read(int(info["size"]))

    paths_js = payloads["dist/paths.js"].decode("utf-8")
    old_paths = "path_1.default.join(os_1.default.homedir(), '.gemini',"
    new_paths = (
        "path_1.default.join("
        "process.env.ANTIGRAVITY_GEMINI_DIR "
        "|| path_1.default.join(os_1.default.homedir(), '.gemini'),"
    )
    paths_count = paths_js.count(old_paths)
    assert paths_count >= 2, f"Expected >=2 .gemini joins in dist/paths.js, found {paths_count}"
    payloads["dist/paths.js"] = paths_js.replace(old_paths, new_paths).encode("utf-8")

    ls_js = payloads["dist/languageServer.js"].decode("utf-8")
    old_ls = "            '--enable_sidecars',\n        ];"
    new_ls = (
        "            '--enable_sidecars',\n"
        "            ...(!wsl && process.env.ANTIGRAVITY_GEMINI_DIR\n"
        "                ? ['--gemini_dir', process.env.ANTIGRAVITY_GEMINI_DIR]\n"
        "                : []),\n"
        "        ];"
    )
    ls_count = ls_js.count(old_ls)
    assert ls_count == 1, f"Expected 1 --enable_sidecars block in dist/languageServer.js, found {ls_count}"
    payloads["dist/languageServer.js"] = ls_js.replace(old_ls, new_ls, 1).encode("utf-8")

    def compute_integrity(data, block_size=4194304):
        blocks = [
            hashlib.sha256(data[i : i + block_size]).hexdigest()
            for i in range(0, len(data), block_size)
        ] or [hashlib.sha256(b"").hexdigest()]
        return {
            "algorithm": "SHA256",
            "hash": hashlib.sha256(data).hexdigest(),
            "blockSize": block_size,
            "blocks": blocks,
        }

    offset = 0
    for rel, info in entries:
        data = payloads[rel]
        info["size"] = len(data)
        info["offset"] = str(offset)
        if "integrity" in info:
            block_size = info["integrity"].get("blockSize", 4194304)
            info["integrity"] = compute_integrity(data, block_size)
        offset += len(data)

    json_bytes = json.dumps(meta, separators=(",", ":")).encode("utf-8")
    json_len = len(json_bytes)
    pad_len = (4 - (json_len % 4)) % 4
    padded_json = json_bytes + (b"\x00" * pad_len)
    string_pickle_size = 4 + len(padded_json)
    outer_pickle_size = 4 + string_pickle_size

    with open(dst_path, "wb") as out:
        out.write(struct.pack("<IIII", 4, outer_pickle_size, string_pickle_size, json_len))
        out.write(padded_json)
        for rel, _ in entries:
            out.write(payloads[rel])
  '';

  envExports =
    optionalString redirectGeminiDir ''
      if [ -z "''${ANTIGRAVITY_GEMINI_DIR:-}" ]; then
        export ANTIGRAVITY_GEMINI_DIR=${escapeShellArg cfg.geminiDir}
      fi
    ''
    + optionalString redirectDesktopHostDir ''
      if [ -z "''${AGY_DESKTOP_HOST_DIR:-}" ]; then
        export AGY_DESKTOP_HOST_DIR=${escapeShellArg cfg.desktopHostDir}
      fi
    '';

  wrappedPackage =
    pkgs.runCommand cfg.package.name
      {
        inherit (cfg.package)
          meta
          ;
      }
      ''
        mkdir -p "$out/bin" "$out/share/antigravity/resources"

        for dir in applications icons; do
          if [ -e "${cfg.package}/share/$dir" ]; then
            ln -s "${cfg.package}/share/$dir" "$out/share/$dir"
          fi
        done

        for entry in "${cfg.package}/share/antigravity"/*; do
          name="$(basename "$entry")"
          case "$name" in
            antigravity|antigravity-app)
              # Copy the main Electron binary so /proc/self/exe resolves inside $out
              # and loads our patched resources/app.asar.
              cp --reflink=auto "$entry" "$out/share/antigravity/$name"
              ;;
            resources)
              ;;
            *)
              ln -s "$entry" "$out/share/antigravity/$name"
              ;;
          esac
        done

        for entry in "${cfg.package}/share/antigravity/resources"/*; do
          name="$(basename "$entry")"
          if [ "$name" = "app.asar" ]; then
            ${
              if redirectGeminiDir then
                ''${getExe pkgs.python3} "${patchAsarScript}" "$entry" "$out/share/antigravity/resources/app.asar"''
              else
                ''ln -s "$entry" "$out/share/antigravity/resources/app.asar"''
            }
          else
            ln -s "$entry" "$out/share/antigravity/resources/$name"
          fi
        done

        ${getExe pkgs.python3} - \
          "${cfg.package}/bin/antigravity" \
          "$out/bin/antigravity" \
          "${cfg.package}/share/antigravity/" \
          "$out/share/antigravity/" <<'PY'
        import os
        import sys

        src_bin, dst_bin, old_prefix, new_prefix = sys.argv[1:5]
        with open(src_bin, "r", encoding="utf-8") as f:
            script = f.read()

        assert old_prefix in script, f"Expected {old_prefix} in {src_bin}"
        script = script.replace(old_prefix, new_prefix)

        exec_idx = script.rfind("\nexec ")
        assert exec_idx != -1, f"Expected final exec line in {src_bin}"

        env_block = """${envExports}""".strip()
        if env_block:
            script = script[:exec_idx] + "\n" + env_block + script[exec_idx:]

        if "NIXOS_OZONE_WL" not in script:
            wayland_flag = ' ${"$"}{NIXOS_OZONE_WL:+${"$"}{WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}'
            target = ' "$@"'
            assert target in script, f"Expected {target!r} in {src_bin}"
            pos = script.rfind(target)
            script = script[:pos] + wayland_flag + script[pos:]

        with open(dst_bin, "w", encoding="utf-8") as f:
            f.write(script)
        os.chmod(dst_bin, 0o755)
        PY
      '';
in
{
  options = {
    programs = {
      antigravity-hub = {
        desktopHostDir = mkOption {
          default = upstreamDesktopHostDir;

          defaultText = literalExpression ''
            "''${config.home.homeDirectory}/.agy-desktop-host"
          '';

          description = ''
            Directory where Antigravity Hub stores headless desktop host
            state. Exported via `AGY_DESKTOP_HOST_DIR` when changed from
            the upstream default.
          '';

          example = literalExpression ''
            "''${config.xdg.stateHome}/antigravity/desktop-host"
          '';

          type = types.str;
        };

        enable = mkEnableOption "Antigravity Hub";

        geminiDir = mkOption {
          default = upstreamGeminiDir;

          defaultText = literalExpression ''
            "''${config.home.homeDirectory}/.gemini"
          '';

          description = ''
            Directory where Antigravity Hub stores its application data
            and configuration. When set to a path other than the upstream
            default, `ANTIGRAVITY_GEMINI_DIR` is exported and the bundled
            `app.asar` is patched so both Electron and `language_server`
            use it instead of `~/.gemini`.
          '';

          example = literalExpression ''
            "''${config.xdg.dataHome}/antigravity"
          '';

          type = types.str;
        };

        package =
          mkPackageOption pkgs "antigravity-hub"
            { };
      };
    };
  };

  config = mkIf cfg.enable {
    home = {
      packages = [
        wrappedPackage
      ];

      sessionVariables = {
        AGY_DESKTOP_HOST_DIR = mkIf redirectDesktopHostDir (
          mkDefault cfg.desktopHostDir
        );

        ANTIGRAVITY_GEMINI_DIR = mkIf redirectGeminiDir (
          mkDefault cfg.geminiDir
        );
      };
    };
  };
}
