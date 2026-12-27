#!/usr/bin/env bash
# interactive beeline prompt with the session settings loaded
exec docker exec -it -e JAVA_TOOL_OPTIONS="--enable-preview --enable-native-access=ALL-UNNAMED" hive4 \
    beeline -u jdbc:hive2://localhost:10000/default -n hive \
    -i /sql/00_setup/01_session_settings.hql
