# Resource lifetime and memory checks · 0.4.12

**Android low-memory risk remains open.** The previous build had an Android LOW_MEMORY exit. The latest Android run stayed alive during the sampled sessions. The matched menu test showed higher total PSS on the new build. Desktop renderer texture reductions alone cannot establish that Android memory pressure is fixed.

## Resource lifetime

- The old cast held the full set of character resources from a preloaded registry. The new registry stores 17 keys, with the keeper and classic outfit sharing a resource path. Each avatar requests its own SpriteFrames and retains the live pack. The legacy portrait and stride texture are requested only by looks that use them. Existing frame atlases and pivots are intact.
- The start screen binds the poster and wordmark only while visible and stops processing while hidden. A menu transition detaches finished rows and tabs, empties offer, preview and progress references, and queues the nodes for deletion. Leaving a postcard invalidates its pending generation. The management shell stays available. Action buttons share three immutable style variants.
- Runtime furniture is split by cabinet so an unused product does not require the whole source grid. A shared cooler serves four categories. Each occupied slot uses the category's existing small unit texture. Cabinet artwork is at most 300 px on its long axis. The artwork adds no full-screen lighting pass.
- The Godot resource cache, canvas, driver and Android allocator can retain pages after a Control releases its references. The tests check the actual node and texture references. They do not assert that the operating system immediately reclaims memory.

## Matched desktop renderer samples

Godot 4.5.1 stable, Compatibility, Windows, RTX 4060 Ti, NVIDIA 610.88, 1080 × 1920. Ran `res://tools/environment_capture.gd -- --profile` with a separate empty output directory in `MARKET_CAPTURE_DIR` for each build. The script uses the same seeded overview, starts a Friday event, employs all four workers and refills the available pool. Per row, it discards 30 frames and samples 180 real process-frame intervals. Calls are median canvas draws from the shop viewport. Texture memory is the engine renderer monitor at the end of the row, measured in MiB. This includes other resident textures.

| Stage | Customers | Median ms 411 → 412 | P95 ms 411 → 412 | Draws 411 → 412 | Textures MiB 411 → 412 |
|---|---:|---:|---:|---:|---:|
| 1 | 5 | 16.67 → 16.67 | 16.82 → 16.83 | 170 → 175 | 118.48 → 76.12 |
| 2 | 7 | 16.67 → 16.66 | 17.08 → 17.16 | 252 → 263 | 118.99 → 77.00 |
| 3 | 9 | 16.67 → 16.67 | 16.87 → 16.95 | 326 → 340 | 120.11 → 81.37 |
| 4 | 11 | 16.67 → 16.67 | 17.13 → 17.04 | 355 → 372 | 120.51 → 81.92 |
| 5 | 13 | 16.68 → 16.67 | 17.13 → 17.16 | 427 → 447 | 121.07 → 85.71 |

[Previous samples](visual/interior-0412/desktop-0411.csv) · [Current samples](visual/interior-0412/desktop-0412.csv)

The opening texture reading fell 35.8%, and the last stage fell 29.2%. More individual displays and signs raised draw counts. A separate live expanded-shop run with 13 customers and four employees measured 240 intervals after warmup. Overview was 16.67 / 17.20 ms median / P95 with 471 world calls. Local detail measured 16.66 / 17.22 ms with 154. Low measured 33.29 / 34.22 ms with 158. High measured 16.67 / 17.37 ms with 163. These are desktop observations under a frame cap.

### Timed synchronous resource requests

In a fresh Godot graphical process run `godot --rendering-method gl_compatibility --script res://tools/interior_benchmark.gd`. The first pass holds the resources while the second pass requests the same paths. A single run gave the following wall times for each group. File caches may already be warm. The timer excludes subsequent rendering and presentation.

| Group | Resources | First ms | Reuse ms |
|---|---:|---:|---:|
| Interior WebPs | 11 | 17.078 | 0.030 |
| Management PNGs | 27 | 21.238 | 0.083 |
| Player and regular shopper | 2 | 14.778 | 0.010 |

## Android investigation

MarketRushQA x86_64 AVD, Android API 37, emulator 36.5.10, host GLES translation on the RTX 4060 Ti, 2 GiB configured RAM, 720 × 1280 override, airplane mode. Sampled `adb shell dumpsys meminfo org.marketrush.idleempire` total proportional set size. A peak below means the largest observed reading, so short allocation spikes between samples can be missed.

### Same opening shop and menu sequence

On each APK, cold-start the unstaffed opening save, enter the shop, tap Team → Upgrades → Missions → Market, sample and close. Repeat ten times, sending the application Home and relaunching after the third and seventh cycles.

| PSS in KiB | 0.4.11 | 0.4.12 |
|---|---:|---:|
| Front menu | 201,574 | 212,412 |
| Shop | 195,586 | 204,266 |
| First cycle | 204,805 | 211,572 |
| First resume | 186,496 | 211,447 |
| Second resume | 187,096 | 212,450 |
| Last cycle | 187,673 | 213,714 |
| Highest sample | 204,805 | 213,838 |

[Previous menu trace](visual/interior-0412/panels-0411.csv) · [Current menu trace](visual/interior-0412/panels-0412.csv)

The new sequence held one PID. Its last cycle was 2,142 KiB above its first. Peak PSS rose 4.4% between runs. The older process released more pages during the first Home transition. These runs cannot separate allocator retention, driver memory and background pressure. The earlier LOW_MEMORY event remains a release concern.

### Five stages and foreground play

Loaded isolated schema-4 saves into both slots on the test AVD. Each stage entered the actual scene and opened the map. Stage one had no workers. Stages two through five had all four. The initial activity timings from Android `am start -W` are distinct from scene load and first playable frame.

| Stage | Cold activity TotalTime ms | Overview PSS KiB |
|---|---:|---:|
| 1 | 989 | 209,506 |
| 2 | 986 | 213,355 |
| 3 | 883 | 214,695 |
| 4 | 954 | 214,655 |
| 5 | 859 | 218,099 |

The stage-five process ran for 5 min 33 s before Home. There were 24 roughly ten-second samples, a temporary ADB disconnect and two further readings after reconnect. PID 9900 survived. Foreground samples ranged from 213,752 to 217,507 KiB and ended at 216,517 KiB. The highest reading across stages was 218,099 KiB. Sales advanced from 604 to 648. After Home, force-stop and cold restart, both saves still held 648 sales, five wings and all four employees. Restart PSS was 212,985 KiB. The original emulator saves were put back and verified byte for byte.

Nine separate SurfaceFlinger latency buffers from the active game layer yielded 566 within-buffer presentation intervals. Removed zero and sentinel timestamps and skipped gaps between buffers. Median 16.74 ms, nearest-rank P95 19.42 ms and maximum 82.13 ms. This sampled the foreground scene only. The Android video uses a separate encoder with its own frame pacing.

[Stage and lifecycle trace](visual/interior-0412/android-0412.csv) · [Presentation samples](visual/interior-0412/presentation.csv) · [Android emulator recording](visual/interior-0412/android.mp4)

## Remaining checks

An earlier local fixed-step UI test passed assertions but logged ObjectDB and eight resources in use at engine shutdown. The full verbose rerun exited cleanly across all 15 suites. A separate capture also showed a transient shutdown warning. Track this intermittent teardown behavior separately from Android process pressure.

Repeat cold and warm loops on a physical low-memory Android device, capture Java/native/graphics breakdowns and process exits under real competing workloads, and extend the foreground soak. The previous SwiftShader GLES failure exceeded GL_MAX_FRAGMENT_UNIFORM_VECTORS (261). The present test used the host GPU and did not exercise that software backend. No physical Android, thermal, iOS or mobile low-quality frame-rate claim follows from these results.
