# Focus continuity

BaraPause does not keep the host process running. The focus view and widget use the stored absolute deadline. Completion reminders are optional local notifications managed by iOS; availability depends on permission and delivery settings. Foregrounding refreshes the Screen Time schedule status without changing it. Device Activity callbacks are system-driven and not guaranteed at exact times while idle.

Physical iPhone acceptance (not covered by simulator compilation): start a five-minute focus timer with permission on, lock the phone, switch apps, and repeat after swiping the app away; verify reminder separately from countdown on relaunch. Check permission denied, manual stop, and restart. Verify a test Screen Time limit before and after backgrounding and permission revocation; recovery must remain explicit. Follow BUILD_SIGNED_IPA.md and verify actual signing, App Group, Family Controls and distribution authorization before delivery.
