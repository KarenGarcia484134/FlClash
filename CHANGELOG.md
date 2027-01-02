# Changelog

## v0.9.51 (2027-01-01)

**Features**

- **tsubasa** Sync tsubasa to v314.72+ (c3939fd2) and enable server knock (62208ab)

## v0.9.50 (2026-12-30)

**Features**

- **tsubasa** Sync tsubasa to v314.03 and expose optional QUIC look SNI (c42bada)

## v0.9.49 (2026-12-27)

**Features**

- **tsubasa** Sync tsubasa to v313.05+ and add hello=browser support (e2fe77d)

## v0.9.48 (2026-12-25)

**Bug Fixes**

- **tsubasa** Quarantine unsupported tsubasa transport modes (5d178fd)

## v0.9.47 (2026-12-25)

**Features**

- **tsubasa** Sync tsubasa to v312.25 and drop single-TCP tunnel (da727a1)

## v0.9.46 (2026-12-23)

**Features**

- **tsubasa** Sync tsubasa to v310.34+ (wire v2) and drop cc-compete (f73978d)

## v0.9.45 (2026-12-21)

**Bug Fixes**

- **tsubasa** Avoid duplicate inactive line in tb list output (0fa4048)

## v0.9.44 (2026-12-21)

**Features**

- **tsubasa,release** Add 233boy-style deploy script and publish Linux server binaries (1de83f9)
- **concord** Untrusted subscriptions keep their DNS listener again, and override scripts see the original profile (16ffb0a)
- **refresh** Confirm subscription updates invoked with a screen reader (daf78a9)
- **refresh** Show the page loading shapes as you pull to update subscriptions (b05edc4)
- **refresh** Draw the delay icon as you pull to refresh the proxies page (2b751aa)
- **concord** Linux TUN auto-redirect can skip devices by MAC address (5ce242e)
- **concord** Profile previews list keys in the order they are applied, with rules last (559cca2)
- **theme** The theme page shows the current font and style next to the live preview (98b200b)
- **tun** The color tray icon shows normal operation when TUN authorization fails. (4f39ff5)
- **tun** TUN switches keep your saved choice when authorization fails. (1d506f1)
- **android** Set the Android VPN addresses yourself; addresses that overlap the fake-IP range are flagged (107e70b)
- **concord** macOS TUN no longer uses its own DNS address as a system upstream (9c1feef)
- **concord** System hosts entries match names written with a trailing dot (1bb2286)
- **profiles** A profile whose rule or mapped exit names a missing proxy is refused instead of silently falling back (66b7bab)
- **profiles** Choose a profile rule's target from the groups and proxies the profile has (ed78bb8)
- **tools** The Tools page groups its entries into core, MITM and settings, with the certificate in its own sheet (be46fcc)
- **profiles** Update profiles by pulling down the list, and open profile resources from the top bar (8fbbe3a)
- **usage** Smoother traffic usage bar transitions and a spring-driven proxy share ring (3346d4c)
- **profiles** The core now builds, scripts and checks each profile (beb879f)
- **usage** Usage bars keep their rhythm and speed when switched midway (be88ed1)
- **icon** Redrawn Android splash screen and launcher icon, with launcher shortcuts in the app's coral (059f633)
- **usage** Usage chart bars and proxy ring animate between days, weeks and months (bf5610b)
- **dashboard** The exit flag turns over on a sphere when the exit country changes (1f42f39)
- **tailscale** Let devices on your tailnet reach TCP and UDP ports of this device that you list under Tailscale > Inbound ports (e143ebd)
- **mitm** Choose a MITM module's exits on the module's own page (1036011)
- **mitm** The MITM module list shows why a module could not be read (8582ae7)
- **mitm** An MITM module that failed to read is read again and applied without turning it off and on (b3bab92)
- **dashboard** The exit flag on the dashboard fades through to the new country's flag (e5e810b)
- **theme** The default theme color now matches the app icon (4ed521d)
- **icon** A whiter app icon background (3c28939)
- **concord** Tailscale peers can reach the local ports listed under mesh.tailscale.inbound (b08b55c)
- **concord** Smart groups avoid members that are intermittently slow (66ef66f)
- **concord** Tailscale nodes with a dialer-proxy send only control and DERP traffic through it (53616ff)
- **concord** Support auto-redirect for TUN on desktop Linux (180e3ed)
- **concord** Update the embedded Tailscale to 1.106.3 (3f406e8)
- **concord** Support older v1 and v2 client certificates for OpenVPN nodes (b614879)
- **concord** Update the Firefox and Safari TLS fingerprints (eef933b)
- **concord** Report every wrongly typed key when a profile is read (f277735)

**Bug Fixes**

- **setup,migration,ci** Preview base patch, keep fork v8 Windows mode, pin Flutter 3.50.3 (3023eb2)
- **ui** Fix Liquid Glass buttons turning white and the interface stuttering on macOS (56666e7)
- **dns** Keep the default DNS servers when adding system DNS to a profile that omits its server list. (f3cf8dc)
- **editor** Recognize TUN MAC address filters as supported in the profile editor (dcda299)
- **profiles** Show the sort completion glyph in headers and bars (435faa4)
- **tun** Show why the system proxy could not be set (8817fa5)
- **mitm** MITM module route exclusions now apply on Android (4ef1b1e)
- **profiles** Push outbound selection within the added rule form (c6364f2)
- **dns** DNS overrides and modules replace the whole nameserver list (38c1140)
- **ui** Use section containers and spacing across grouped pages and sheets (023c271)
- **concord** Fix some connections breaking after a network switch (3f78ffd)
- **concord** Fix some subscription nodes failing to connect (ws REALITY, trojan over ws, ECH, SSH host keys) (7bf3f29)
- **concord** When a profile fails to apply, connections are refused instead of going direct (be1c092)
- **ui** Pages line up their first section at one height, and sheets show loading at their top corner (26ac39c)
- **profiles** An emptied DNS nameserver override no longer breaks a profile (b2cac2f)
- **sheet** Smoother sheet page changes while the keyboard closes (8456736)
- **concord** Fix ECH nodes failing after the server rotates its keys; new keys are taken only from a server whose certificate matches the public name (d6236aa)
- **android** Fix the Android VPN permission dialog lingering or leaving the quick settings tile unresponsive (c982039)
- **network** Connecting a split-tunnel VPN or another network adapter no longer drops open connections (eebd621)
- **profiles** A custom profile no longer offers a proxy that is in none of its groups as an exit (0431d73)
- **ui** Fix the glass outline vanishing abruptly as a menu closes into an option value or the outbound mode (6500181)
- **ui** Fix a liquid glass menu flashing as it finishes opening (0e11fb8)
- **update** On Android TV, update prompts open with the Update or Download button selected (c49d32f)
- **tailscale** Tailscale shows as suspended instead of connecting while on-demand rules suspend FlClash (49bab1c)
- **profiles** Subscription updates on Windows and Linux identify as FlClash again in the default User-Agent (4324c74)
- **concord** Fix VLESS, VMess and Trojan nodes over gRPC or reused XHTTP staying unreachable for a while after a network change or wake from sleep (75e06da)
- **concord** Count a body a MITM script returns against the body buffer limit (6965358)
- **concord** Refuse a broken MRS domain set while still loading sets an older mihomo wrote (caae2ce)
- **concord** Use default-nameserver only when the system DNS is the TUN's own (1fbdd84)
- **concord** Fix the TUN's link DNS not being restored on the interface it was set on (3eb1568)
- **concord** Fix Linux auto-redirect rules being installed by a TUN that no longer owns them (05abff3)
- **concord** Fix UDP relays holding resources after they are dropped (de27f1e)
- **concord** Fix TUIC UDP traffic stalling when several senders wait for a full queue (b129c6e)
- **concord** Fix AnyTLS connections stalling on an idle session that had already ended (1eb8b2c)
- **build** Fix a crash, which also stopped the VPN, after the system switched between light and dark while the app was in the background (8ecb5c4)
- **theme** Removed the red theme preset that looked the same as the default color; anyone who had picked it moves to the default (d7b30a4)
- **tailscale** The Tailscale page explains that TUN is off after TUN authorization fails (f3c0d26)
- **macos** The app icon glyph no longer has a hard white rim, and the macOS dark icon style matches the light one (9942714)
- **dashboard** The home profile card lines its stats up with the card edges and uses a shorter label for proxy groups (f00ba23)
- **macos** Fixed the pale halo around the app icon in the macOS dark icon style (bb3ba92)
- **concord** Fix Tailscale failing to load when two cores start at once (37fee42)
- **concord** Fix some rule regexes with character classes being rejected (880b746)
- **concord** Fix the Android VPN stopping or losing traffic after a temporary TUN read error (4865bec)
- **macos** On macOS, the app icon has a dark background in the dark icon style (4d24f68)
- **helper** Fix TUN authorization failing on Windows after upgrading over an older version whose Helper service was left behind (9d30cfe)
- **android** On Android, an in-app update asks for the permission to install apps first, and keeps the download if the install is cancelled (e95fa3b)
- **linux** On Linux, if FlClash was pinned to the panel or favorites, pin it again after this update (41c03ce)
- **linux** The app icon shows in the KDE Plasma overview on Wayland (b1983d9)
- **tailscale** Tailscale devices show the machine name set in the admin console instead of the OS hostname (02daac7)
- **rules** Added rules no longer mark TAILSCALE as an invalid policy while Tailscale is on (2aafd4b)
- **android** Show why the Android VPN stopped when its tunnel failed (588a82e)
- **android** Keep connections open when the Android network stays the same (b584297)
- **focus** Make the keyboard focus ring visible on primary-colored buttons (14a4a5b)
- **app** Fix holding Escape closing a dialog and the editor's find bar together (f394f80)
- **dashboard** Fix keyboard focus landing on the flag badge after the dashboard's status messages close (2755446)
- **helper** Fix LAN devices unable to reach the proxy port on Windows with the Helper service installed (289548f)
- **network** Fixed all connections dropping every 30 seconds on Windows with Teredo enabled (250ac34)
- **helper** Show TUN as off after its authorization fails and ask again when it is turned back on (4b96085)
- **profiles** Save a subscription its script completes (303b5ff)
- **concord** Fix the core on 32-bit ARM Android devices (e2641f0)
- **editor** Fix Escape and typing in the input method being taken by the wrong page (117c1bc)
- **dashboard** The dashboard status cards work with the keyboard and D-pad on every device (3556939)
- **core** Startup failures show their reason on every platform (f1192cd)

**Performance**

- **concord** Unchanged subscription resources are no longer downloaded again (6f229a2)
- **probes** Switching an unrelated proxy group no longer rechecks the outbound IP (aa3ad92)

## v0.9.43 (2026-12-19)

**Features**

- **proxy** Add tsubasa protocol support and share-link import (88d8054)

## v0.9.42 (2026-12-16)

**Bug Fixes**

- **tailscale** Prefer direct UDP sockets, filter TUN interfaces, and retry disco ping (3462ff2)

## v0.9.41 (2026-12-16)

**Features**

- Migrate fork features onto upstream v0.9.6 and patched Concord core (985f814)
- **concord** The core no longer crashes when a Tailscale node answers a TSMP ping or refuses a peer's connection (8e74096)
- **usage** Show the proxy share on a tick ring in traffic statistics and details, with a dash when there is no traffic (2cc4f11)
- **concord** Delay tests report a timeout when dialing fails at the deadline (8cd5c45)
- **dashboard** Explore outbound quality and memory history on the dashboard (c7b2777)
- **ui** Refresh navigation, icons, text selection and accessibility (0fd5a45)
- **profiles** Import editable templates and protect unsaved profile changes (7e648b0)
- **proxies** Search large groups and see delay results as they arrive (bf11949)
- **usage** Explore traffic totals and rankings by time period (58bf395)
- **requests** Inspect routes and filter captured requests on desktop (11a3170)
- **mitm** Import Surge, Loon and Quantumult X modules (6542230)
- **tailscale** Join a tailnet and choose an upstream per profile (503bd17)
- **core** Run on Concord with smart groups and faster rule loading (5e1d1d5)

**Bug Fixes**

- **dashboard** Bring the memory card settings and replace buttons closer together on wide dashboards (6abb849)
- **requests** Give the top hosts table more room by removing the hint below it (6a35ac0)
- **dashboard** Simplify the dashboard traffic usage card on mobile and desktop (4cd3f6c)
- **desktop** Improve desktop service startup, shutdown and tray controls (e64db21)
- **android** Keep VPN startup and restarts in sync with settings (474c59c)

## v0.9.40 (2026-12-09)

**Features**

- **proxies** Refine node UDP layout and add scenario support chips (75a5602)

## v0.9.39 (2026-12-09)

**Features**

- **proxies** Add STUN UDP and NAT type check to node info (a7a7ea1)

## v0.9.38 (2026-12-09)

**Features**

- **ip-quality** Integrate dklyIPdatabase lookup in status card and node info (2e539cb)

## v0.9.37 (2026-12-07)

**Features**

- **dashboard** Allow selecting a proxy group for outbound IP checks (6f3c4cf)

## v0.9.36 (2026-11-30)

**Bug Fixes**

- **tailscale** Correct tailnet IPv6 range and retry disco ping for direct path (cc3e3c5)

## v0.9.35 (2026-11-26)

**Features**

- **connection** Create or update custom routing rules directly from a request detail page (9f8c65f)
- **routing,listeners** Search and filter custom routings and multi-port listeners by status, profile, or target (1dec000)
- **about** Icons and even spacing for the update settings on the About page (1951468)
- **window** Pause live updates on desktop while the screen is asleep or locked (0981835)
- **update** Install macOS updates from inside the app (73a0182)
- **proxies** Proxy groups unfold smoothly as one block (94288d7)
- **connection** Connection, request, DNS, outbound IP and log details use smaller text with more room (a27fab5)
- **prism_ui** List rows follow a smaller text size, as they already did a larger one (83214b6)
- **prism_ui** The phone tab bar spaces five tabs and sets out icons and labels as iOS does (219bc95)
- **about** The automatic update check and the update channel moved from General settings to the About page (7b97a68)
- **logs** Filter logs from a button beside search (0db670d)
- **logs** Set the log level from the Logs page (ef7dc6e)
- **requests** Connections become Requests: connections by minute with All, Active and Failed counts, conditions on app, exit, rule or protocol, a timeline for each connection, DNS queries, segments that keep their place, and new rows held under a desktop pointer (9c931f7)
- **update** Choose between stable and prerelease updates in the settings; the prerelease check finds the newest release and names the installed prerelease (562e11f)
- **ui** Lists and cards share one set of margins, so rows line up across pages (8fc8909)
- **dashboard** The dashboard's outbound mode card is titled Outbound, leaving its mode buttons more room (0eb1e11)
- **ui** Grouped lists match iOS 27: row heights, margins, corners and section spacing (79d5a59)
- **logs** On desktop, Logs moves from the sidebar into Tools (46522eb)
- **connections** Connections on macOS, Windows and Linux show the icon of the app that made them (888a1df)
- **navigation** Requests sits right after Proxies in the desktop sidebar (f18f92e)
- **connections** Connections that failed to connect now show in the requests list, with the reason (8736f48)
- **update** When an update has no file to download, the app opens the release page to download it by hand (afe7136)

**Bug Fixes**

- **proxies** A rounder, larger delay test icon on proxy cards (0105a4f)
- **prism_ui** Navigation bar tabs fit their titles, and a tap near a tab's edge selects it (4abbd15)
- **dashboard** Live connections on the dashboard open on the active ones (8682368)
- **rules** The rule type picker and rule lists show rule types as profiles write them, such as DOMAIN-KEYWORD, and rule search finds a rule by that name (9b01010)
- **core** A stop whose answer is lost with the connection to the core no longer turns the proxy back on when the core comes back (06643c3)
- **setup** Restarting the core with TUN on no longer hangs when it has to ask for authorization again (932826b)
- **core** On desktop, a restart asked for while the core is still starting, such as after installing the helper, now restarts it, and the core can start again after a start whose local connection setup hung (f95f0f1)
- **core** On Android, stopping while the core is still starting no longer leaves it running, and a start that failed while sending settings to the core no longer blocks the next start (7a63bb4)
- **probes** Recheck watched service failures with backoff (fee1b89)
- **probes** Service checks recover automatically when a chain switches to a working front proxy (1a57072)
- **setup** Dashboard checks wait for startup to finish when you tap Start as the app opens (fac7b07)
- **l10n** Shorter descriptions in network, DNS and general settings (18eaaea)
- **segmented-control** Segmented controls follow the system's reduce motion setting (a47cac5)
- **connected-button** Screen readers can now switch the dashboard's outbound mode (d45da9d)
- **scaffold** On wider phones the top bar buttons line up with the list cards below them (21846fc)
- **scaffold** Opening search puts the cursor in its field even when something else on the page has the focus (e3b13e7)
- **android** App icons in access control and connections load from the cache instead of being redrawn every day (e3ebcf1)
- **core** On macOS, connections show the app that opened them again (30817b4)
- **window** A hidden window no longer takes the foreground from a full-screen game on Windows (6611671)
- **linux** The Linux window is no longer drawn shifted toward the bottom left on NVIDIA and other drivers without glBlitFramebuffer (0ff56e5)
- **tray** When the menu bar or tray icon cannot be shown, the log says why (746f7b0)
- **macos** Intel Macs render with Skia again, fixing the hang at launch on older GPUs (0d3a33f)
- **dashboard** Service checks show the address Claude and ChatGPT actually saw, not only the node's exit address (b16e2db)
- **core** Gemini check no longer reports Hong Kong and Macau nodes as unsupported (80a86bc)
- **core** macOS no longer collects defunct dscacheutil processes each time TUN is turned on or off (e7b017e)
- **config** The default bypass list no longer skips the proxy for public 172.2* addresses, and the default fake-ip filter names Windows' real connectivity check hosts (80cc61b)
- **ui** Pages open and close again after the display sleeps or changes (ce13953)
- Harden v0.9.5 merge compatibility across database migration, backup restore, and release packaging (4486906)

**Performance**

- **code_forge** Large files open in the editor without a pause (c5c7ef0)
- **db** Profiles with many rules, groups or proxies open and update without stalling the screen (c8d1e9d)
- **route** Pages that load their data open at once with a spinner instead of pausing before they slide in (b2267cb)
- **android** Use less battery on Android in the background (7393ea4)
- **ui** Open list editors and pages over others more smoothly (8eb40a9)
- **dashboard** Smoother dashboard and tab switches, with one redraw a second while connected (edc6709)
- **proxies** Smoother proxy pages when switching groups, sorting and scrolling (e21abb4)
- **prism_ui** Swiping back on phones drops fewer frames (49df9ea)

## v0.9.34 (2026-11-21)

**Features**

- **dashboard** One status button gathers core, update and resource states, with counts, download progress and new card icons (a89b339)
- **rules** Added rules can go to named custom exits; a profile's script and added rules run together and open from the extend page (c8b34f2)
- **proxy** PAC mode for the desktop system proxy; new Windows installs bypass <local>; GTK apps on KDE Plasma follow the proxy (7633c3c)
- **dns** respect-rules, hosts and cache-algorithm in the DNS overrides; macOS system DNS through tun.dns-mode native (ca2693a)
- **logs** Open a log on a phone to select and copy it (c85bf3a)
- **resources** Geo resources update automatically by default (1b2ea11)
- **desktop** Impeller on Windows and Intel Macs; the Apple Silicon download no longer carries Intel code (848583d)
- Update the core to mihomo v1.19.34, with editor completion for its new keys (e57e5ac)

**Bug Fixes**

- **core** A start that fails or a lost Core says why; a mixed port of 0 is replaced; the mixed port opens without a profile (8298573)
- **config** Process rules match by default; picked override keys are written as set, empty included (044f5b5)
- **android** WireGuard, Hysteria2 and TUIC reconnect after a network change; core sockets opened before the VPN are protected (b13cf52)
- **dashboard** Service and exit IP checks no longer fail while the proxy starts, stops or changes network (408aaa9)
- **core** HTTPUpgrade share links no longer import as WebSocket (47824d4)
- **connections** App icons show whenever the app is known and keep their place while loading (5c5964f)
- **desktop** macOS tray windows stay on the current Space; windows use the target display's scale; AppImage without a bundled libstdc++; cleaner deb removal; the Windows installer only stops its own processes (c620dc9)
- **ui** Pages open at the top and on the selected profile; sheets open from sheets as pages; the editor shows its spinner and grows its sheet; calmer success and warning colors; remote icons hold their size (b08bcd9)
- Normalize prerelease pubspec version, checksums, and changelog merges (eda5475)
- Harden v0.9.4 release packaging, DB migration, and Tailscale exit resolution (fa8ad41)

**Performance**

- **connections** Connections rank and sort off the UI thread; proxy and group icons use less memory (19fb1b0)

## v0.9.33 (2026-11-20)

**Bug Fixes**

- **backup,routing** Prevent profile reload races and apply restored custom routings to Core reliably across all restore modes (2bbeece)
- **tailscale** Align Tailscale DERP direct fallback probe timeout with dial budget, back off premature post-read drops, and exclude FlClash TUN interfaces from Tailscale endpoints (4ab8b78)

## v0.9.32 (2026-11-19)

**Bug Fixes**

- **ci,update** Fix release workflow CA certificate bundling, self-update platform matching, and changelog merging (4d935ed)
- **config,proxies** Fix inbound listener validation, dialer-proxy cycle checks, node secret redaction, and UI stability issues (d876766)
- **tailscale** Fix Tailscale concurrency races, DERP fallback cleanup, active polling lifecycle, and state reset handling (5097ebd)
- **backup,routing** Preserve custom routing rules and profile selections across backup and restore, and harden rule validation (6107a4f)
- **tailscale** Dial every Tailscale DERP relay directly first and fall back to the connection proxy only when direct fails or is blocked (db8dec1)

## v0.9.31 (2026-11-06)

**Features**

- **connections** Merged requests and connections; quick edit lists (52b975f)
- **ui** iOS 27 transitions, press and text selection; smoother pages (bb47f2c)
- **update** Download and install updates in the app (b8f84b3)
- **core** One delay test timeout; VPN crash and startup fixes (2a5a42c)

**Bug Fixes**

- **core** Auto-select leaves an unusable first node at once (7d5db7e)
- **access** Keep selections a filter hides (63aaf6d)

## v0.9.30 (2026-11-05)

Internal improvements only.

## v0.9.29 (2026-11-05)

**Bug Fixes**

- **tailscale** 自建 DERP 回退代理后可自动切回直连：直连自建 DERP（如成都）一时失败而改走代理后，每 30 秒重试直连，恢复后自动断开代理连接并改为直连，不再一直卡在代理上；直连只占用一半拨号时间，留出时间回退代理 (a0bab81)

## v0.9.28 (2026-11-03)

**Features**

- **ui** 上游新功能：iOS 风格开关、搜索栏和菜单，深色模式对比度提升，页面可延伸到 Android 导航栏下方；访问控制状态显示在底部；配置二维码与「手机投到电视」链接；节点菜单可「添加到本地代理」，延迟测试超时可调；IP 质量结果保留三天；可手动清除 DNS 缓存，切换网络时自动清除；打开应用不再重新加载正在运行的 VPN (0d98a9d)
- **database** 数据库升级到 v22：自动补齐自定义分流表和 IP 质量表，从 0.9.27 及更早版本升级都不会丢失自定义分流 (7ddb6b1)
- **access** 访问控制状态显示在底部栏 (e8aac17)
- **config** 通用覆写改为可选，设置生效更快 (5d6552d)
- **dashboard** IP 质量结果缓存三天；安卓仪表盘更简洁 (8176cce)
- 内核升级到 mihomo v1.19.33 (0817c3b)
- **tray** 托盘状态图标改为彩色；macOS 可选单色 (bbfafde)
- **desktop** 侧边栏模糊效果；Windows 修复；保留非 FlClash 设置的系统代理 (6928521)
- **profiles** 配置二维码、手机投到电视链接，更多节点字段 (eaaf3e3)
- **proxies** 可将节点添加到本地代理；延迟测试超时可调 (0f9f89c)
- **theme** 深色模式对比度提升，应用图标更新 (a4fc067)
- **ui** iOS 风格开关、可拉伸面板、菜单和长按排序 (ae902ed)
- **ui** 页面可延伸到 Android 导航栏下方 (4837fb3)
- **core** 可手动清除 DNS 缓存，切换网络时自动清除 (09e7e56)

**Bug Fixes**

- **config** 注意：通用覆写改为可选，不再强制写入 tcp-concurrent、unified-delay、ipv6: false 和 geodata-loader，需要的话请在订阅或「通用覆写」中自行开启 (5d6552d)
- 二开页面和测试跟进上游的底部间距和可选通用覆写 (7ddb6b1)
- **android** 安卓：打开应用不再重新加载正在运行的 VPN (99b3381)

**Performance**

- **editor** 大文件和面板中的编辑器更流畅 (7035edd)

## v0.9.27 (2026-10-30)

**Bug Fixes**

- **tailscale** Tailscale：在本页改了连接代理后点「重新连接」会立即应用并用新代理重建节点，不再误报所选代理「不在当前配置中」（自定义配置和脚本配置也按实际生效的配置判断，未生效时提示点「重新连接」）；自建 DERP 若在 DERP 列表下发前已经通过代理连上，拿到列表后会断开并改为直连；设备间点对点 UDP 改为优先直连，失败才走代理；设备延迟显示中继走的是直连还是代理；出口节点改为从提供出口节点的设备中选择，也可选不使用、自动或手动输入，设置失败时在页面显示原因；状态里的「代理」改名为「节点名」 (a0671bd)

## v0.9.26 (2026-10-30)

**Features**

- **tailscale** Tailscale 自建 DERP 服务器自动直连：域名不在 tailscale.com 下的 DERP 节点（及其所在区域）不再经过连接代理，避免中继延迟被绕到国外（如 40ms 变成 400ms）；直连在 Android 上绑定到实际网络，不会绕回 VPN；直连失败时自动改走连接代理；官方 DERP 和控制服务器仍走所选代理 (7a5b151)

## v0.9.25 (2026-10-30)

**Bug Fixes**

- **tailscale** 修复切换网络后 Tailscale 无法重连：连接代理为直连时控制服务器连接被重置，页面停在「连接中」且不显示原因，现在会提示选择连接代理；所选连接代理不在当前配置中被改为直连时也会提示；「连接」在连接中或出错时也可点击（显示为「重新连接」），会立即重试卡在已登出状态的节点；连接代理不支持 UDP 时 magicsock 改用直连 UDP 套接字，不再报「Rebind IPv4 failed: failed to bind any ports」；网络区域不再显示重复的连接按钮，没有设备时也不显示测速按钮 (0f7f176)

## v0.9.24 (2026-10-30)

**Features**

- **proxies** 代理节点长按菜单新增「查看节点信息」：显示节点名称、协议类型、服务器、端口、传输方式、TLS/Reality/Flow/SNI、UDP 等配置及当前延迟和所属策略组；UUID、密码、私钥、short-id 等敏感字段默认隐藏，可点击显示或复制；支持将完整节点配置复制为 YAML 或 JSON；长按策略组时显示类型、成员及当前选择，来自代理集合等缺少配置的节点会给出提示 (2ac2c1e)

## v0.9.23 (2026-10-23)

**Features**

- **dashboard** 桌面端仪表盘新增「自定义分流」与「重启内核」快捷卡片：位于策略组卡片下方（窗口较矮时并排在策略组摘要旁，两列布局中单独成行），可直接查看生效分流数量并进入设置 (274d7ad)

## v0.9.22 (2026-10-22)

**Features**

- **dashboard** 「超时的策略组」面板新增「全部重试」与单组重试按钮，重新测试超时策略组的全部节点延迟，测试中显示加载状态；恢复的策略组标记为「已恢复」，全部恢复后显示成功提示 (de2517c)

## v0.9.21 (2026-10-22)

**Features**

- **update** 发现新版本时可点「立即更新」在应用内直接下载并安装：自动选择对应平台与架构的安装包，显示可取消的下载进度并校验 SHA256；Android 调起系统安装器（首次需允许安装未知应用），Windows 运行安装程序后退出，macOS 打开 dmg；Linux 及下载失败时可改为打开发布网页；已连接时通过应用代理下载 (317be11)

## v0.9.20 (2026-10-21)

**Bug Fixes**

- **connections** 修复 Windows 上实时连接大量条目进程名为空：Windows 默认开启「查找进程」（仅在原为关闭时自动开启一次）；进程名为空时用进程路径中的文件名补全，内核自身发起的连接显示为 mihomo；连接详情新增进程路径 (7c0700d)

## v0.9.19 (2026-10-20)

**Features**

- **dashboard** 仪表盘「策略组」卡片的超时徽章可点按，列出超时的策略组（当前节点及失败原因）并一键跳转；代理页在超时策略组名旁标注「超时」，标签页布局显示当前节点的失败提示 (959218d)
- **macos** 新增 Intel (x64) 版 macOS 安装包 (c2ce9ac)

## v0.9.18 (2026-10-20)

**Features**

- **tailscale** 点“连接”后不再误显示“需要登录”，节点启动期间显示“连接中”并自动刷新到最终状态；切换 Wi-Fi/移动数据后节点立即重新连接（无需重新登录）并自动复查状态；设备列表新增延迟测试（全部测试/点按或长按单个测试），显示直连或中继 DERP 区域 (4e7e401)

## v0.9.17 (2026-10-19)

**Bug Fixes**

- **dashboard** 修复仪表盘插件布局重启后还原：自定义分流、重启核心卡片的位置不再被移到末尾；增删、排序立即写入存储，切到后台时也会保存 (d5b3f2d)

## v0.9.16 (2026-10-18)

**Features**

- **update** 检查更新改为指向本分支仓库：发现新版本时显示中文更新说明，「前往下载」直接打开对应版本的发布页；预览构建（build-*）、预发布和草稿不会触发更新提示。「关于」页的项目链接改为本分支，另保留上游项目链接，内核链接指向本分支的补丁内核 (97920b6)

## v0.9.15 (2026-10-18)

**Bug Fixes**

- **ui** 修复桌面端（Windows 等）在多端口监听、自定义分流、前置代理等出站选择页中搜索后点击节点无效、关键字被清空的问题：现在点击搜索结果会直接选中并生效 (3d063e1)

## v0.9.14 (2026-10-17)

**Bug Fixes**

- **core** 修复订阅（大配置文件）合并时丢弃分支改动：节点前置代理（dialer-proxy）的增加/修改/移除、指向配置内分组或节点的自定义分流规则、使用配置出站或子规则的多端口监听、Tailscale 节点的前置代理现在都会生效；多端口监听页的子规则选项恢复显示 (51755f1)

## v0.9.13 (2026-10-17)

**Bug Fixes**

- **tailscale** 修复 v0.9.12 刷新订阅时报错 `proxy [Tailscale] not found`：合并大配置文件时保留注入的 Tailscale 节点 (31807f0)

## v0.9.12 (2026-10-17)

**Breaking Changes**

- **network** 桌面端 TUN 设置改为按项覆盖：未单独指定的项跟随配置文件，已修改过的值会保留 (cb08088)

**Features**

- **theme** 新增「界面风格」设置：经典（默认，保持原有界面）/ 新版（上游 v0.9.1 新设计） (8c41c05)
- 同步上游 FlClash v0.9.1，带来以下改动 (8d4f974)
- **l10n** 新增法语、西班牙语、韩语翻译 (f43755c)
- **android** 移除 Firebase 统计与崩溃上报 (bc72bba)
- **network** 桌面端 TUN 可按项设置；修复系统代理与托盘问题 (cb08088)
- **theme** 重新设计主题色与配色风格 (5eafd7a)
- **dashboard** 仪表盘围绕当前出口重新设计 (9bd258f)
- **profiles** 在配置详情中管理外部资源；自定义分组支持 include-all (0bac500)
- **proxies** 代理组以卡片展示，分组标签改为 chip (2ea52fd)
- **views** 连接、请求和 DNS 以可排序表格展示 (da6fb0a)
- **ui** 可选两级液态玻璃效果与滑动选择菜单 (7c9627f)
- **ui** iOS 风格的界面层级、弹窗与面板；TV 焦点更清晰 (9bd2286)

**Bug Fixes**

- **ui** 修复文本框粘贴与中文输入问题 (5607f70)
- **core** 超大配置文件不再导致崩溃；下载时信任内核 CA 证书 (5984c16)

**Performance**

- **android** 代理繁忙时 Android 界面更流畅 (2201c19)

## v0.9.11 (2026-10-17)

**Features**

- **listeners** 新增「多端口监听」页面：为指定节点、分组或子规则开设独立端口，自动注入配置并检查端口冲突 (05f96f1)

## v0.9.10 (2026-10-16)

**Features**

- **config** 编辑生成的配置后自动应用；应用配置时可关闭现有连接；新增「重启内核」卡片 (185889c)

## v0.9.9 (2026-10-16)

**Features**

- **proxies** 在代理页长按节点即可为其设置前置代理（dialer-proxy） (9af53b1)

## v0.9.8 (2026-10-16)

**Features**

- **routing** 仪表盘新增自定义分流卡片；配置列表中可按配置开关自定义分流 (042654b)

## v0.9.7 (2026-10-16)

**Features**

- **routing** 自定义分流的出站选择器和列表显示延迟 (df601c7)

## v0.9.6 (2026-10-16)

**Features**

- **routing** 新增自定义分流：按规则把流量导向指定节点或分组，自动注入配置 (3aacb3d)
- **routing** 自定义分流编辑器，可按配置文件分别启用 (967b6d6)
- **routing** 自定义分流成为独立的扩展标签页，支持复制 (7e7c5fd)
- **l10n** 自定义分流相关文案 (676c244)
- **tailscale** Tailscale 可视化配置：显示登录状态，自动注入节点与规则 (a5d002d)
- **tailscale** 显示 Tailscale 本机节点与对端设备，可一键设置分流 (0d21bc7)
- **tailscale** Tailscale 连接代理、按网络环境给出提示、可作为分流目标、完整的对端规则 (1723eda)

**Bug Fixes**

- **tailscale** 多次应用配置时保持同一个节点，能识别被包装的节点并跟随其真实状态 (32d87e0)
- **core** Tailscale 登录事件不再被日志级别过滤 (40be226)
- **android** 安装包同时使用 v1+v2+v3 签名，兼容更多设备 (62d1096)
- 正式版不再显示 PRE 角标 (a2d185a)

## v0.9.5 (2026-11-26)

**Features**

- **about** Icons for the update settings on the About page (1951468)
- **window** Pause live updates on desktop while the screen is asleep or locked (0981835)
- **update** Install macOS updates from inside the app (73a0182)
- **requests** Pick a request list's status from a menu with counts, and read each record as one line with its labels after it (2d1126f)
- **proxies** Proxy groups unfold smoothly as one block (94288d7)
- **requests** Status filters on the request lists say when they have nothing instead of showing no search results (617223a)
- **connection** Larger status filters above the request lists (bf6c3c2)
- **connection** Connection, request, DNS, outbound IP and log details use smaller text with more room (a27fab5)
- **prism_ui** List rows follow a smaller text size, as they already did a larger one (83214b6)
- **prism_ui** The phone tab bar spaces five tabs and sets out icons and labels as iOS does (219bc95)
- **navigation** On phones, Requests joins the tab bar while HTTP capture is on (32e40e4)
- **about** The automatic update check and the update channel moved from General settings to the About page (7b97a68)
- **logs** Filter logs from a button beside search (0db670d)
- **logs** Set the log level from the Logs page (ef7dc6e)
- **requests** Connections become Requests: connections by minute with All, Active and Failed counts, conditions on app, exit, rule or protocol, a timeline for each connection, DNS queries, segments that keep their place, and new rows held under a desktop pointer (9c931f7)
- **update** Choose between stable and prerelease updates in the settings (562e11f)
- **ui** Lists and cards share one set of margins, so rows line up across pages (8fc8909)
- **dashboard** The dashboard's outbound mode card is titled Outbound, leaving its mode buttons more room (0eb1e11)
- **ui** Grouped lists match iOS 27: row heights, margins, corners and section spacing (79d5a59)
- **logs** On desktop, Logs moves from the sidebar into Tools (46522eb)
- **connections** Connections on macOS, Windows and Linux show the icon of the app that made them (888a1df)
- **navigation** Requests sits right after Proxies in the desktop sidebar (f18f92e)
- **connections** Connections that failed to connect now show in the requests list, with the reason (8736f48)
- **update** When an update has no file to download, the app opens the release page to download it by hand (afe7136)

**Bug Fixes**

- **ui** Even spacing for the update settings on the About page and a rounder, larger delay test icon on proxy cards (0105a4f)
- **prism_ui** Navigation bar tabs fit their titles, and a tap near a tab's edge selects it (4abbd15)
- **dashboard** Live connections on the dashboard open on the active ones (8682368)
- **rules** The rule type picker shows rule types as profiles write them, and rule search finds a rule by that name, such as DOMAIN-KEYWORD (da96bd0)
- **rules** Rule lists show rule types as profiles write them, such as DOMAIN-KEYWORD instead of DOMAIN_KEYWORD (9b01010)
- **prism_ui** Cap the five-destination dock at the widest iPhone's row (6df8325)
- **update** The prerelease update check finds the newest release behind many releases of other lines, and the update card names the installed prerelease, not only its X.Y.Z (14e87f4)
- **core** A stop whose answer is lost with the connection to the core no longer turns the proxy back on when the core comes back (06643c3)
- **setup** Restarting the core with TUN on no longer hangs when it has to ask for authorization again (932826b)
- **core** On desktop, a restart asked for while the core is still starting, such as after installing the helper, now restarts it, and the core can start again after a start whose local connection setup hung (f95f0f1)
- **core** On Android, stopping while the core is still starting no longer leaves it running, and a start that failed while sending settings to the core no longer blocks the next start (7a63bb4)
- **probes** Space out automatic service rechecks (a588140)
- **probes** Recheck watched service failures with backoff (fee1b89)
- **probes** Service checks recover automatically when a chain switches to a working front proxy (1a57072)
- **setup** Dashboard checks wait for startup to finish when you tap Start as the app opens (fac7b07)
- **l10n** Shorter descriptions in network, DNS and general settings (18eaaea)
- **segmented-control** Segmented controls follow the system's reduce motion setting (a47cac5)
- **connected-button** Screen readers can now switch the dashboard's outbound mode (d45da9d)
- **scaffold** On wider phones the top bar buttons line up with the list cards below them (21846fc)
- **scaffold** Opening search puts the cursor in its field even when something else on the page has the focus (e3b13e7)
- **android** App icons in access control and connections load from the cache instead of being redrawn every day (e3ebcf1)
- **core** On macOS, connections show the app that opened them again (30817b4)
- **window** A hidden window no longer takes the foreground from a full-screen game on Windows (6611671)
- **linux** The Linux window is no longer drawn shifted toward the bottom left on NVIDIA and other drivers without glBlitFramebuffer (0ff56e5)
- **tray** When the menu bar or tray icon cannot be shown, the log says why (746f7b0)
- **macos** Intel Macs render with Skia again, fixing the hang at launch on older GPUs (0d3a33f)
- **dashboard** Service checks show the address Claude and ChatGPT actually saw, not only the node's exit address (b16e2db)
- **core** Gemini check no longer reports Hong Kong and Macau nodes as unsupported (80a86bc)
- **core** macOS no longer collects defunct dscacheutil processes each time TUN is turned on or off (e7b017e)
- **config** The default bypass list no longer skips the proxy for public 172.2* addresses, and the default fake-ip filter names Windows' real connectivity check hosts (80cc61b)
- **ui** Pages open and close again after the display sleeps or changes (ce13953)
- **release** Release files drop "dev" from their names, and the website lists every download again (a8c4144)

**Performance**

- **code_forge** Large files open in the editor without a pause (c5c7ef0)
- **db** Profiles with many rules, groups or proxies open and update without stalling the screen (c8d1e9d)
- **mitm** The MITM page opens without a stutter the first time (9281e12)
- **route** Pages that load their data open at once with a spinner instead of pausing before they slide in (b2267cb)
- **android** Use less battery on Android in the background (7393ea4)
- **ui** Open list editors and pages over others more smoothly (8eb40a9)
- **dashboard** Smoother dashboard and tab switches, with one redraw a second while connected (edc6709)
- **proxies** Smoother proxy pages when switching groups, sorting and scrolling (e21abb4)
- **prism_ui** Swiping back on phones drops fewer frames (49df9ea)

## v0.9.4 (2026-11-19)

**Features**

- **logs** Open a log's details to select and copy it on a phone (c85bf3a)
- **resources** Enable automatic resource updates by default (1b2ea11)
- **ui** Let open rows be disabled and toggle rows carry a subtitle and be disabled (f3df1b6)
- **profiles** Open scripts and global added rules from the extend page's own rows and bars (e409406)
- **package** Release files carry the core line and the full version, as in FlClash-dev-0.9.4-windows-amd64-setup.exe (016dc8b)
- **rules** Added rules can go to custom exits, each set to its own target on the profile's extension page (c8b34f2)
- **proxy** Bypass <local> by default on new Windows installs (ea458b5)
- Update the core to mihomo v1.19.34; the config editor completes Snell v6, multi-user shadowsocks listeners and the mieru listener's tcp-idle-timeout (e57e5ac)
- **dns** Add respect-rules, hosts and cache-algorithm to the DNS overrides (ca2693a)
- **tun** Set the macOS system DNS through tun.dns-mode native (695bd9e)
- **dashboard** The dashboard status button shows a count or download progress, and its cards cycle and confirm in place (c6d1b4d)
- **desktop** Windows and Intel Macs render with Impeller, and the Apple Silicon macOS download no longer carries Intel code (848583d)
- **dashboard** Gather the core, update and resource statuses into one dashboard button whose cards open like an alert (a89b339)
- **profiles** Run a profile's extend script and its added rules together (79a6f91)
- **dashboard** New dashboard icons for service status and proxy groups (aacc062)

**Bug Fixes**

- **connections** Hold an app icon's room while it loads (474920c)
- **ui** Hold a remote icon's size while it loads and once it shows (6be6fde)
- **package** Let the deb postrm remove a launcher link that is gone (99bc411)
- **connections** Connections show the app's icon whenever the app is known (5c5964f)
- **config** Process rules now match by default; "Always find process" looks up the process of every connection (044f5b5)
- **mitm** Ask before turning on a module whose file cannot be read (7140e37)
- **mitm** Refresh trust after a partial certificate installation fails (7801976)
- **mitm** Ask by the module file and write answers onto the current row (f29013b)
- **database** Let the v26 upgrade go on past a module file it cannot read (f1623e1)
- **dashboard** Answer the modules awaiting consent from their card (0a55a31)
- **mitm** Keep whether a module awaits consent in its row (2d31f10)
- **mitm** Head a capture that fails to read with its own words (3d05b37)
- **mitm** Say when a gRPC frame is shown compressed for inflating too far (96b405f)
- **mitm** Tell a browser that holds the CA without trusting it apart on Linux (57b9b6c)
- **mitm** Ask before a module never agreed to runs what an update brings (a0eda19)
- **mitm** Run a module's file deletions one at a time (036f462)
- **proxies** End a long group tab where its more menu row ends (f124cf6)
- **ui** Keep long user names on one line beside their row's title (0fdd955)
- **editor** The editor shows its loading indicator as it opens instead of a blank page (e56d779)
- **editor** The profile preview and editor opened from a sheet grow it to full height before scrolling (cafc288)
- **windows** Installing or removing FlClash on Windows no longer closes FlClash rs (fc3e8bb)
- **config** A mixed port of 0 is replaced by a working port and the app says so (609dfc3)
- **core** A lost Core connection says so and stops the run instead of showing "core done" (396f2b5)
- **android** An Android start that the VPN service gives up says why (153a04b)
- **setup** A start that fails while applying the profile says why (65de33a)
- **core** The stopped core card says why the core stopped (8298573)
- **requests** Grouped requests open on the newest group (49becb3)
- **tools** The tools page no longer opens scrolled to the bottom (b08bcd9)
- **window** Place the window with the target display's scale (fad47df)
- **core** Share links of HTTPUpgrade proxies no longer import as WebSocket (47824d4)
- **window** A macOS window shown from the tray stays on the current Space and a title-bar double click restores it from maximized; a Linux window drag starts from the press or touch that began it (c620dc9)
- **core,dashboard** Service status and exit IP checks no longer show a failure while the proxy starts, stops or changes network (408aaa9)
- **android** Reopen WireGuard, Hysteria2 and TUIC links after a network change (b13cf52)
- **linux** Build the AppImage without a bundled libstdc++ (39a54ac)
- **config** Write a picked override key as it is, empty included (e1669a6)
- **core** Protect core sockets opened before the Android VPN (43a7af8)
- **ui** Open sheets from a sheet as its next page (fa5663f)
- **ui** Success and warning colors are easier to read and calmer on banners and badges (4f4bff8)
- **build** Keep this machine's paths out of release binaries (3ddcdf6)
- **profiles** Fade a profile card's press once the mouse drags off (c1c9332)
- **core** Open the mixed port without a profile (26747be)
- **home** The tools page no longer opens scrolled to its end (1a0ab61)
- **profiles** The profiles page opens on the selected profile without a jump (e750293)

**Performance**

- **connection,core** Rank and sort connections off the UI isolate (19fb1b0)
- **icons** Proxy and group icons use less memory on screens below 4x (df8b684)

## v0.9.3 (2026-11-04)

**Features**

- **connections** Merged requests and connections; quick edit lists (52b975f)
- **ui** iOS 27 transitions, press and text selection; smoother pages (bb47f2c)
- **update** Download and install updates in the app (b8f84b3)
- **core** One delay test timeout; VPN crash and startup fixes (2a5a42c)

**Bug Fixes**

- **core** Auto-select leaves an unusable first node at once (7d5db7e)
- **access** Keep selections a filter hides (63aaf6d)

## v0.9.2 (2026-10-24)

**Features**

- **access** Access control state shown in a bar at the bottom (e8aac17)
- **config** Optional general overrides; settings apply sooner (5d6552d)
- **dashboard** IP quality cached for 3 days; simpler Android dashboard (8176cce)
- Update the core to mihomo v1.19.33 (0817c3b)
- **tray** Colored tray status icons; monochrome option on macOS (bbfafde)
- **desktop** Sidebar blur; Windows fixes; keeps system proxies FlClash didn't set (6928521)
- **profiles** Profile QR codes, phone-to-TV links, more proxy fields (eaaf3e3)
- **proxies** Add proxies to local proxies; adjustable delay test timeout (0f9f89c)
- **theme** Higher-contrast dark mode and a refreshed app icon (a4fc067)
- **ui** iOS-style docked search and menus; bar buttons lift on hover (0d98a9d)
- **ui** iOS-style switches, stretchy sheets, menus and long-press reordering (ae902ed)
- **ui** Pages scroll under the Android navigation bar (4837fb3)
- **core** Clear the DNS cache by hand or on network change (09e7e56)

**Bug Fixes**

- **android** Opening the app no longer reloads a running VPN (99b3381)

**Performance**

- **editor** Smoother editor for large files and in sheets (7035edd)

## v0.9.1 (2026-10-17)

**Breaking Changes**

- **network** Desktop TUN keys follow the profile unless picked; changed values carry over (cb08088)

**Features**

- **l10n** French, Spanish and Korean translations (f43755c)
- **android** No more Firebase analytics or crash reporting (bc72bba)
- **network** Per-key desktop TUN settings; system proxy and tray fixes (cb08088)
- **theme** Redesigned theme colors and color styles (5eafd7a)
- **dashboard** A redesigned dashboard around the current exit (9bd258f)
- **profiles** Profile-detail resources and include-all in custom groups (0bac500)
- **proxies** Proxy groups as cards, group tabs as chips (2ea52fd)
- **views** Sortable tables for connections, requests and DNS (da6fb0a)
- **ui** Optional two-tier Liquid Glass and slide-to-pick menus (7c9627f)
- **ui** iOS-style surfaces, alerts and sheets; clearer TV focus (9bd2286)

**Bug Fixes**

- **ui** Fix pasting and Chinese input in text fields (5607f70)
- **core** Large profiles no longer crash; downloads trust core CAs (5984c16)

**Performance**

- **android** Smoother Android UI while the proxy is busy (2201c19)

## v0.9.0 (2026-10-14)

**Breaking Changes**

- **views** DNS and NTP override toggles are removed; picked keys apply to every profile (491fae1)
- **database** Custom overwrites are removed; rebuild them as custom profiles (1677024)

**Features**

- **views** Per-key DNS, NTP, sniffer and TUN settings (491fae1)
- **profiles** Custom profiles (3abda78)
- **ui** Stacked sheets, context menus and a sort mode (8c43053)
- **providers** DNS, Hosts and ports apply without a restart (532ebf0)
- **android** Launcher shortcuts and one-step on-demand access (d3fa225)
- **core** Share link import and mrs rule sets (2fa2f7f)

**Bug Fixes**

- **database** Unreadable settings no longer block startup or restores (1677024)
- **desktop** Windows and Linux desktop fixes (94a25f4)
- **core,helper** The elevated Core only answers its owner (d780cb8)

## v0.8.99 (2026-10-03)

**Features**

- **editor** Editor word wrap and snippets (e131675)
- **dashboard** More dashboard cards (e62afb7)
- **views** Hide timed-out nodes and search every list (8378c70)
- **ui** Sidebar, floating dock and drag to go back (841d603)
- **ui** New app glyphs, empty states and theme page (ee6a497)
- **overwrite** Invalid override warnings and rule presets (46fb7fe)
- **config** DNS query log and per-key DNS/NTP overrides (a390a42)
- **core** Proxied service checks and outbound IP risk (8068e68)
- **platform** Tray hotkeys, node delays and a delay test (1e97716)

**Bug Fixes**

- **core** A changed resource link is now used by the next sync and by auto update (ff23f30)
- **core** DNS lookups no longer fail on networks that report no DNS servers (e55f6d1)
- **proxies** Smaller icons in icon-only group headers (786a6ab)
- **core,android** Push notifications reconnect in Doze (1e9955d)
- **backup,database** Restores never apply halfway (bee8f24)

## v0.8.98 (2026-09-14)

**Bug Fixes**

- **resources** Refresh the geo file size and time after an update finishes (c5bf5bd)
- **core** Keep the core running while Windows sleeps with the app suspended (60f371a)

## v0.8.97 (2026-09-10)

**Features**

- **ui** Rework the app UI and refresh the localization (26cfbaf)
- **app** Rework the app layer and window handling, and add proxy authentication (aaf934c)
- **desktop** Rework the desktop runners, packaging, and native build (c0fcbc0)
- **android** Rework the Android VPN service and lifecycle handling (ae29f38)
- **plugins** Rework the desktop plugins and add the Helper service and Rust bridge (adf715f)
- **core** Rework the core IPC and process lifecycle (c6eaa0a)

<!-- changelog:frozen -->
<!-- Entries below predate the structured pipeline. Their wording is kept as written; only the heading and list style were normalized. -->

## v0.8.96 (2026-08-17)

- Optimize commented policy
- Fix whole group delay test failing on Windows
- Optimize package icon loading and connections polling

## v0.8.95 (2026-08-14)

- Optimize core service
- Optimize Android TV launcher icon
- Optimize back navigation
- Optimize more details
- Fix some issues
- Optimize app layout
- Optimize focus control
- Adjust android process

## v0.8.94 (2026-07-11)

- Fix macos performance issue
- Support custom global-ua
- Update core
- Optimize some details
- Fix linux silent launching not working

## v0.8.93 (2026-05-29)

- Support custom overwrite
- Support run on demand
- Optimize windows ipc
- Optimize windows arm64
- Optimize build
- Optimize some details
- Update core

## v0.8.92 (2026-02-02)

- Add sqlite store
- Optimize android quick action
- Optimize backup and restore
- Optimize more details

## v0.8.91 (2025-12-12)

- Fix windows some issues
- Optimize overwrite handle
- Optimize access control page
- Optimize some details

## v0.8.90 (2025-10-08)

- Fix android tile service
- Support append system DNS
- Fix some issues
- Update changelog

## v0.8.89 (2025-09-27)

- Fix some issues
- Optimize Windows service mode
- Update core
- Update changelog

## v0.8.88 (2025-09-23)

- Add android separates the core process
- Support core status check and force restart
- Optimize proxies page and access page
- Update flutter and pub dependencies
- Update go version
- Optimize more details
- Update changelog

## v0.8.87 (2025-07-29)

- Optimize desktop view
- Optimize logs, requests, connection pages
- Optimize windows tray auto hide
- Optimize some details
- Update core
- Update changelog

## v0.8.86 (2025-06-15)

- Fix windows tun issues
- Optimize android get system dns
- Optimize more details
- Update changelog

## v0.8.85 (2025-06-07)

- Support override script
- Support proxies search
- Support svg display
- Optimize config persistence
- Add some scenes auto close connections
- Update core
- Optimize more details

## v0.8.84 (2025-05-01)

- Fix windows service verify issues
- Update changelog

## v0.8.83 (2025-05-01)

- Add windows server mode start process verify
- Add linux deb dependencies
- Add backup recovery strategy select
- Support custom text scaling
- Optimize the display of different text scale
- Optimize windows setup experience
- Optimize startTun performance
- Optimize android tv experience
- Optimize default option
- Optimize computed text size
- Optimize hyperOS freeform window
- Add developer mode
- Update core
- Optimize more details
- Add issues template
- Update changelog

## v0.8.82 (2025-04-18)

- Optimize android vpn performance
- Add custom primary color and color scheme
- Add linux nad windows arm release
- Optimize requests and logs page
- Fix map input page delete issues
- Update changelog

## v0.8.81 (2025-04-08)

- Add rule override
- Update core
- Optimize more details
- Update changelog

## v0.8.80 (2025-03-10)

- Optimize dashboard performance
- Fix some issues
- Fix unselected proxy group delay issues
- Fix asn url issues
- Update changelog

## v0.8.79 (2025-03-07)

- Fix tab delay view issues
- Fix tray action issues
- Fix get profile redirect client ua issues
- Fix proxy card delay view issues
- Add Russian, Japanese adaptation
- Fix some issues
- Update changelog

## v0.8.78 (2025-03-05)

- Fix list form input view issues
- Fix traffic view issues
- Update changelog

## v0.8.77 (2025-03-05)

- Optimize performance
- Update core
- Optimize core stability
- Fix linux tun authority check error
- Fix some issues
- Fix scroll physics error
- Update changelog

## v0.8.75 (2025-02-09)

- Add windows storage corruption detection
- Fix core crash caused by windows resource manager restart
- Optimize logs, requests, access to pages
- Fix macos bypass domain issues
- Update changelog

## v0.8.74 (2025-02-03)

- Fix some issues
- Update changelog

## v0.8.73 (2025-02-02)

- Update popup menu
- Add file editor
- Fix android service issues
- Optimize desktop background performance
- Optimize android main process performance
- Optimize delay test
- Optimize vpn protect
- Update changelog

## v0.8.72 (2025-01-10)

- Update core
- Fix some issues
- Update changelog

## v0.8.71 (2025-01-09)

- Remake dashboard
- Optimize theme
- Optimize more details
- Update flutter version
- Update changelog

## v0.8.70 (2024-12-09)

- Support better window position memory
- Add windows arm64 and linux arm64 build script
- Optimize some details

## v0.8.69 (2024-12-06)

- Remake desktop
- Optimize change proxy
- Optimize network check
- Fix fallback issues
- Optimize lots of details
- Update change.yaml
- Fix android tile issues
- Fix windows tray issues
- Support setting bypassDomain
- Update flutter version
- Fix android service issues
- Fix macos dock exit button issues
- Add route address setting
- Optimize provider view
- Update changelog
- Update CHANGELOG.md

## v0.8.67 (2024-11-09)

- Add android shortcuts
- Fix init params issues
- Fix dynamic color issues
- Optimize navigator animate
- Optimize window init
- Optimize fab
- Optimize save

## v0.8.66 (2024-10-26)

- Fix the collapse issues
- Add fontFamily options

## v0.8.65 (2024-10-26)

- Update core version
- Update flutter version
- Optimize ip check
- Optimize url-test

## v0.8.64 (2024-10-12)

- Update release message
- Init auto gen changelog
- Fix windows tray issues
- Fix urltest issues
- Add auto changelog
- Fix windows admin auto launch issues
- Add android vpn options
- Support proxies icon configuration
- Optimize android immersion display
- Fix some issues
- Optimize ip detection
- Support android vpn ipv6 inbound switch
- Support log export
- Optimize more details
- Fix android system dns issues
- Optimize dns default option
- Fix some issues
- Update readme

## v0.8.60 (2024-09-17)

- Fix build error2
- Fix build error
- Support desktop hotkey
- Support android ipv6 inbound
- Support android system dns
- fix some bugs

## v0.8.59 (2024-09-09)

- Fix delete profile error

## v0.8.58 (2024-09-08)

- Fix submit error 2
- Fix submit error
- Optimize DNS strategy
- Fix the problem that the tray is not displayed in some cases
- Optimize tray
- Update core
- Fix some error

## v0.8.57 (2024-09-02)

- Fix tun update issues
- Add DNS override
- Fixed some bugs
- Optimize more detail
- Add Hosts override

## v0.8.56 (2024-08-26)

- fix android tip error
- fix windows auto launch error

## v0.8.55 (2024-08-25)

- Fix windows tray issues
- Optimize windows logic
- Optimize app logic
- Support windows administrator auto launch
- Support android close vpn

## v0.8.53 (2024-08-15)

- Change flutter version
- Support profiles sort
- Support windows country flags display
- Optimize proxies page and profiles page columns

## v0.8.52 (2024-08-11)

- Update flutter version
- Update version
- Update timeout time
- Update access control page
- Fix bug

## v0.8.51 (2024-08-05)

- Optimize provider page
- Optimize delay test
- Support local backup and recovery
- Fix android tile service issues

## v0.8.49 (2024-07-31)

- Fix linux core build error
- Add proxy-only traffic statistics
- Update core
- Optimize more details
- Merge pull request #140 from txyyh/main
- 添加自建 F-Droid 仓库相关 workflow
- Rename readme fingerprint
- Rename workflow deploy repo name
- Add download guide to README
- Add push release files to fdroid-repo

## v0.8.48 (2024-07-25)

- Optimize proxies page
- Fix ua issues
- Optimize more details

## v0.8.47 (2024-07-22)

- Fix windows build error

## v0.8.46 (2024-07-22)

- Update app icon
- Fix desktop backup error
- Optimize request ua
- Change android icon
- Optimize dashboard

## v0.8.44 (2024-07-18)

- Remove request validate certificate
- Sync core

## v0.8.43 (2024-07-18)

- Fix windows error

## v0.8.42 (2024-07-18)

- Fix setup.dart error
- Fix android system proxy not effective
- Add macos arm64

## v0.8.41 (2024-07-17)

- Optimize proxies page
- Support mouse drag scroll
- Adjust desktop ui
- Revert "Fix android vpn issues"
- This reverts commit 891977408e6938e2acd74e9b9adb959c48c79988.

## v0.8.40 (2024-07-15)

- Fix android vpn issues
- Fix android vpn issues
- Rollback partial modification

## v0.8.39 (2024-07-15)

- Fix the problem that ui can't be synchronized when android vpn is occupied by an external
- Override default socksPort,port

## v0.8.38 (2024-07-14)

- Fix fab issues

## v0.8.37 (2024-07-14)

- Update version
- Fix the problem that vpn cannot be started in some cases
- Fix the problem that geodata url does not take effect

## v0.8.36 (2024-07-13)

- Update ua
- Fix change outbound mode without check ip issues
- Separate android ui and vpn
- Fix url validate issues 2
- Add android hidden from the recent task
- Add geoip file
- Support modify geoData URL

## v0.8.35 (2024-07-07)

- Fix url validate issues
- Fix check ip performance problem
- Optimize resources page

## v0.8.34 (2024-07-04)

- Add ua selector
- Support modify test url
- Optimize android proxy
- Fix the error that async proxy provider could not selected the proxy

## v0.8.33 (2024-07-01)

- Fix android proxy error
- Fix submit error
- Add windows tun
- Optimize android proxy
- Optimize change profile
- Update application ua
- Optimize delay test

## v0.8.32 (2024-06-28)

- Fix android repeated request notification issues

## v0.8.31 (2024-06-28)

- Fix memory overflow issues

## v0.8.30 (2024-06-27)

- Optimize proxies expansion panel 2
- Fix android scan qrcode error

## v0.8.29 (2024-06-27)

- Optimize proxies expansion panel
- Fix text error

## v0.8.28 (2024-06-26)

- Optimize proxy
- Optimize delayed sorting performance
- Add expansion panel proxies page
- Support to adjust the proxy card size
- Support to adjust proxies columns number
- Fix autoRun show issues
- Fix Android 10 issues
- Optimize ip show

## v0.8.26 (2024-06-22)

- Add intranet IP display
- Add connections page
- Add search in connections, requests
- Add keyword search in connections, requests, logs
- Add basic viewing editing capabilities
- Optimize update profile

## v0.8.25 (2024-06-19)

- Update version
- Fix the problem of excessive memory usage in traffic usage.
- Add lightBlue theme color
- Fix start unable to update profile issues
- Fix flashback caused by process

## v0.8.23 (2024-06-16)

- Add build version
- Optimize quick start
- Update system default option

## v0.8.22 (2024-06-16)

- Update build.yml
- Fix android vpn close issues
- Add requests page
- Fix checkUpdate dark mode style error
- Fix quickStart error open app
- Add memory proxies tab index
- Support hidden group
- Optimize logs
- Fix externalController hot load error

## v0.8.21 (2024-06-13)

- Add tcp concurrent switch
- Add system proxy switch
- Add geodata loader switch
- Add external controller switch
- Add auto gc on trim memory
- Fix android notification error

## v0.8.20 (2024-06-12)

- Fix ipv6 error
- Fix android udp direct error
- Add ipv6 switch
- Add access all selected button
- Remove android low version splash

## v0.8.19 (2024-06-10)

- Update version
- Add allowBypass
- Fix Android only pick .text file issues

## v0.8.18 (2024-06-09)

- Fix search issues

## v0.8.17 (2024-06-09)

- Fix LoadBalance, Relay load error
- Fix build.yml4
- Fix build.yml3
- Fix build.yml2
- Fix build.yml
- Add search function at access control
- Fix the issues with the profile add button to cover the edit button
- Adapt LoadBalance and Relay
- Add arm
- Fix android notification icon error

## v0.8.16 (2024-06-08)

- Add one-click update all profiles
- Add expire show

## v0.8.15 (2024-06-06)

- Temp remove tun mode
- Remove macos in workflow
- Change go version

## v0.8.14 (2024-06-06)

- Update Version
- Fix tun unable to open

## v0.8.13 (2024-06-06)

- Optimize delay test2
- Optimize delay test
- Add check ip
- add check ip request

## v0.8.12 (2024-06-06)

- Fix the problem that the download of remote resources failed after GeodataMode was turned on, which caused the
  application to flash back.
- Fix edit profile error
- Fix quickStart change proxy error
- Fix core version

## v0.8.10 (2024-06-05)

- Fix core version

## v0.8.9 (2024-06-05)

- Update file_picker
- Add resources page
- Optimize more detail
- Add access selected sorted
- Fix notification duplicate creation issue
- Fix AccessControl click issue

## v0.8.7 (2024-05-31)

- Fix Workflow
- Fix Linux unable to open
- Update README.md 3
- Create LICENSE
- Update README.md 2
- Update README.md
- Optimize workFlow

## v0.8.6 (2024-05-31)

- optimize checkUpdate

## v0.8.5 (2024-05-30)

- Fix submit error

## v0.8.4 (2024-05-30)

- add WebDAV
- add Auto check updates
- Optimize more details
- optimize delayTest

## v0.8.2 (2024-05-15)

- upgrade flutter version

## v0.8.1 (2024-05-15)

- Update kernel
- Add import profile via QR code image

## v0.8.0 (2024-05-11)

- Add compatibility mode and adapt clash scheme.

## v0.7.14 (2024-05-07)

- update Version
- Reconstruction application proxy logic

## v0.7.13 (2024-05-06)

- Fix Tab destroy error

## v0.7.12 (2024-05-06)

- Optimize repeat healthcheck

## v0.7.11 (2024-05-06)

- Optimize Direct mode ui

## v0.7.10 (2024-05-06)

- Optimize Healthcheck
- Remove proxies position animation, improve performance
- Add Telegram Link
- Update healthcheck policy
- New Check URLTest
- Fix the problem of invalid auto-selection

## v0.7.8 (2024-05-05)

- New Async UpdateConfig
- add changeProfileDebounce
- Update Workflow
- Fix ChangeProfile block
- Fix Release Message Error

## v0.7.7 (2024-05-04)

- Update Selector 2

## v0.7.6 (2024-05-04)

- Update Version
- Fix Proxies Select Error

## v0.7.5 (2024-05-03)

- Fix the problem that the proxy group is empty in global mode.
- Fix the problem that the proxy group is empty in global mode.

## v0.7.4 (2024-05-03)

- Add ProxyProvider2

## v0.7.3 (2024-05-03)

- Add ProxyProvider
- Update Version
- Update ProxyGroup Sort
- Fix Android quickStart VpnService some problems

## v0.7.1 (2024-05-01)

- Update version
- Set Android notification low importance
- Fix the issue that VpnService can't be closed correctly in special cases
- Fix the problem that TileService is not destroyed correctly in some cases
- Adjust tab animation defaults
- Add Telegram in README_zh_CN.md
- Add Telegram

## v0.7.0 (2024-04-30)

- update mobile_scanner
- Initial commit
