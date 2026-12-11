# Technical PoC Catalogue – consolidated draft

| Group | Scenarios | Evidence |
| --- | --- | --- |
| Home | Vietnamese layout; offline 30 ngày; refresh giờ tùy chọn; reboot; battery saver; stale tap; multi widget | Device logs/test video |
| Lock (10 đã duyệt) | Rectangular, Inline, Android native, refresh không unlock, offline, consistency, auth tap, AOD, compatibility guide, battery/reboot | Device matrix |
| Notification (12) | Android/iOS local, offline30, iOS pending horizon, Doze, reboot, unopened30–90, time change, Focus, auth tap, fallback duplicate, revoke/disable | Schedule và observed delivery |
| Personalization (8 đã duyệt) | System/light/dark, font, layout, common config, reset, favorites, accessibility, OS constraints – mapping đề xuất | Screenshots/test |
| Data Storage (15 đã duyệt) | Package verify, tamper, offline, update failure, backup, bundled recovery, migration, revoke, schedule, storage, version, cooldown, settings isolation, backup exclusion, upgrade – mapping đề xuất | Test data/evidence |
| Security (18 đã duyệt) | Permission, endpoint, TLS, signature, key rotation, private storage, logs, SDK, dependency, scan, manual test, auth, no tracking, privacy, recovery, revoke, repository, release gate – mapping đề xuất | Security report |
| Cost (8 đã duyệt) | Build environment, account, devices, hosting, AI tools, content effort, scale, annual cost – mapping đề xuất | Actual estimate |
| Release (12) | Android signing, iOS signing, Android upload, TestFlight upload, install, upgrade, widget release, notification release, content update, SDK/permission, data flow, rebuild/hotfix | Signed build and test evidence |

PoC ở Technical Design sau các gate trước. Pass criteria định lượng chốt sau đo thực tế; không giả định OS đảm bảo refresh. Các mapping đề xuất không thay thế scenario gốc chưa truy xuất được.
