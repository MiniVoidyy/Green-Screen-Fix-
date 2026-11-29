# Changelog

## v3 (latest)
- Zero-delay startup: applies fix_green_screen=1 immediately at boot
- 2000-iteration tight spin catches the panel node sub-millisecond
- Brief fallback polling only if tight spin misses
- S8 (dreamlte/dreams2lte/dream2lte), S9 (starlte/star2lte), S10 (beyond0/1/2lte), Note 9 (greatlte/crownlte)
- AOSP panel driver paths included
- Works with KernelSU, Magisk, APatch
- Same UI look as earlier versions

## v3-fast
- Startup timeout down to 3000ms
- Tight spin 100 iterations, fallback spin 1000 iterations per cycle
- Poll interval 30ms

## v2
- Added Note 9 variants (greatlte*, crownlte*)
- Added AOSP panel paths (soc/*, virtual/graphics/fb0, class/graphics/fb0, msm_fb*, exynos-fb.*)

## v1
- Initial open-source release (MIT)
- Ultra-fast boot apply: background worker from post-fs-data, sub-ms reaction to the panel node
- Configurable apply delay (0-30000 ms, default 0 = fastest)
- WebUI control panel for KernelSU/MMRL: toggle, delay slider, live status + log, Apply now
- Magisk action button support
- Automatic panel node detection across devices
- service.sh verify/reapply safety net
- Clean installer with device detection and default config