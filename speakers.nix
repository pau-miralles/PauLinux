{ pkgs, ... }:
let
  speakerSink = "alsa_output.pci-0000_c1_00.6.analog-stereo";

  # toggle for audio jack
  dsp = pkgs.writeShellApplication {
    name = "dsp";
    runtimeInputs = [ pkgs.pipewire pkgs.jq pkgs.gnused pkgs.coreutils ];
    text = ''
      id="$(pw-dump | jq -r \
        '.[] | select(.info.props?."node.name" == "effect_input.fw_speakers") | .id' | head -n1)"
      [ -n "$id" ] || { echo "effect_input.fw_speakers not found" >&2; exit 1; }
      cur="$(pw-metadata -n filters "$id" filter.smart.disabled 2>/dev/null \
        | sed -n "s/.*value:'\([^']*\)'.*/\1/p" | head -n1 || true)"
      if [ "$cur" = true ]; then state=OFF; else state=ON; fi
      set_dsp() {
        pw-metadata -n filters "$id" filter.smart.disabled "$1" Spa:String:JSON >/dev/null
        echo "Speaker DSP: $2"
      }
      case "''${1:-toggle}" in
        on)     set_dsp false ON ;;
        off)    set_dsp true OFF ;;
        toggle) if [ "$cur" = true ]; then set_dsp false ON; else set_dsp true OFF; fi ;;
        status) echo "Speaker DSP: $state" ;;
        *)      echo "Usage: dsp [on|off|toggle|status]" >&2; exit 1 ;;
      esac
    '';
  };
in
{
  services.pipewire.extraLv2Packages = [ pkgs.lsp-plugins ];
  environment.systemPackages = [ dsp ];

  services.pipewire.extraConfig.pipewire."99-speakers"."context.modules" = [
    {
      name = "libpipewire-module-filter-chain";
      flags = [ "nofail" ];
      args = {
        "node.description" = "Framework Speakers DSP";
        "media.name" = "Framework Speakers DSP";
        "filter.graph" = {
          nodes = [
            # 60 Hz 8th-order Butterworth HPF + 10-band EQ
            {
              type = "builtin"; name = "eq"; label = "param_eq";
              config.filters = [
                { type = "bq_highpass";  freq = 60.0;   gain = 0.0;    q = 0.5098; }
                { type = "bq_highpass";  freq = 60.0;   gain = 0.0;    q = 0.6013; }
                { type = "bq_highpass";  freq = 60.0;   gain = 0.0;    q = 0.9000; }
                { type = "bq_highpass";  freq = 60.0;   gain = 0.0;    q = 2.5629; }
                { type = "bq_peaking";   freq = 504.0;  gain = -19.43; q = 1.578; }
                { type = "bq_peaking";   freq = 966.2;  gain = -5.07;  q = 2.910; }
                { type = "bq_peaking";   freq = 1840.5; gain = 14.63;  q = 7.487; }
                { type = "bq_peaking";   freq = 1883.7; gain = -23.21; q = 0.538; }
                { type = "bq_peaking";   freq = 2432.8; gain = 3.49;   q = 7.585; }
                { type = "bq_peaking";   freq = 3938.6; gain = 7.05;   q = 13.154; }
                { type = "bq_peaking";   freq = 4721.8; gain = -4.37;  q = 5.377; }
                { type = "bq_peaking";   freq = 5615.7; gain = 8.39;   q = 6.981; }
                { type = "bq_peaking";   freq = 6400.9; gain = -6.85;  q = 2.444; }
                { type = "bq_highshelf"; freq = 9555.7; gain = 1.96;   q = 1.500; }
              ];
            }

            # LSP Multiband Compressor (Modern, envb=None, -0.51 dB preamp)
            {
              type = "lv2"; name = "mbc";
              plugin = "http://lsp-plug.in/plugins/lv2/mb_compressor_stereo";
              control = {
                mode = 1; envb = 0; g_in = 0.943;
                cbe_1 = 1; sf_1 = 250.0; cbe_2 = 1; sf_2 = 1250.0; cbe_3 = 1; sf_3 = 5000.0;
                cbe_4 = 0; cbe_5 = 0; cbe_6 = 0; cbe_7 = 0;
                ce_0 = 1; al_0 = 0.1585; at_0 = 150.0; rt_0 = 300.0; cr_0 = 5.0; kn_0 = 0.2512;
                mk_0 = 1.0;
                ce_1 = 1; al_1 = 0.0631; at_1 = 150.0; rt_1 = 200.0; cr_1 = 3.0; kn_1 = 0.3548;
                mk_1 = 1.7783;
                ce_2 = 1; al_2 = 0.0631; at_2 = 100.0; rt_2 = 150.0; cr_2 = 3.0; kn_2 = 0.3548;
                mk_2 = 1.7783;
                ce_3 = 1; al_3 = 0.0631; at_3 = 80.0;  rt_3 = 120.0; cr_3 = 4.0; kn_3 = 0.3548;
                mk_3 = 1.7783;
              };
            }

            # Stereo widener 120% + LSP Limiter (Herm Thin, ALR off, no oversampling)
            {
              type = "builtin"; name = "st_l"; label = "mixer";
              control = { "Gain 1" = 1.2; "Gain 2" = -0.2; };
            }
            {
              type = "builtin"; name = "st_r"; label = "mixer";
              control = { "Gain 1" = -0.2; "Gain 2" = 1.2; };
            }
            {
              type = "lv2"; name = "lim";
              plugin = "http://lsp-plug.in/plugins/lv2/limiter_stereo";
              control = {
                mode = 0; ovs = 0; th = 1.0; lk = 4.0; at = 2.0; rt = 8.0; boost = 1; alr = 0;
              };
            }
          ];
          links = [
            { output = "eq:Out 1";  input = "mbc:in_l"; }
            { output = "eq:Out 2";  input = "mbc:in_r"; }
            { output = "mbc:out_l"; input = "st_l:In 1"; }
            { output = "mbc:out_r"; input = "st_l:In 2"; }
            { output = "mbc:out_l"; input = "st_r:In 1"; }
            { output = "mbc:out_r"; input = "st_r:In 2"; }
            { output = "st_l:Out";  input = "lim:in_l"; }
            { output = "st_r:Out";  input = "lim:in_r"; }
          ];
          inputs = [ "eq:In 1" "eq:In 2" ];
          outputs = [ "lim:out_l" "lim:out_r" ];
        };
        "capture.props" = {
          "node.name" = "effect_input.fw_speakers";
          "media.class" = "Audio/Sink";
          "audio.channels" = 2;
          "audio.position" = [ "FL" "FR" ];
          "filter.smart" = true;
          "filter.smart.name" = "fw_speakers";
          "filter.smart.target" = { "node.name" = speakerSink; };
        };
        "playback.props" = {
          "node.name" = "effect_output.fw_speakers";
          "node.passive" = true;
          "node.dont-fallback" = true;
          "audio.channels" = 2;
          "audio.position" = [ "FL" "FR" ];
          "stream.dont-remix" = true;
        };
      };
    }
  ];
}
