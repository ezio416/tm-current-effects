// - all Dev:: (and related) calls for the plugin live here
// - this should make it easier for maintainers and reviewers
// - namespaced so source files can be grepped for "Danger::"

#if TMNEXT

// valid for game version 2026-12-01_21_31

namespace Danger {
    // indices
    const uint I_SCENE_GHOST_CLIPS_MGR = 37;
    const uint I_SCENE_ARENA_VIS_MGR   = 56;

    // offsets
    const uint16 O_APP_CAMERA_CONTROL         = GetMemberOffset("CTrackMania", "GameScene") + 0x10;
    const uint16 O_APP_VEHICLE_MGR            = GetMemberOffset("CTrackMania", "GameScene") + 0x8;
    const uint16 O_ARENA_CURRENT_REPLAY       = GetMemberOffset("CSmArena", "Rules") + 0xb8;
    const uint16 O_ARENA_RULES_GHOSTS_START   = GetMemberOffset("CSmArenaRules", "RulesStateEndTime") + 0x4;
    const uint16 O_ARENA_RULES_LAP_COUNT      = GetMemberOffset("CSmArenaRules", "RulesMode") - 0x30;
    const uint16 O_ARENA_VIS_MGR_WP_COUNT     = 0x1318;
    const uint16 O_CAMERA_CONTROL_ACTIVE      = 0x80;
    const uint16 O_GHOST_CLIPS_MGR_CLIP_IDS   = GetMemberOffset("NGameGhostClips_SMgr", "Ghosts") + 0x10;
    const uint16 O_GHOST_CP_BUFFER            = GetMemberOffset("CGameCtnGhost", "NbRespawns") + 0x8;
    const uint16 O_GHOST_SCRIPT_GHOST         = GetMemberOffset("CGameGhostScript", "Result") - 0x8;
    const uint16 O_MAP_CP_COUNT               = GetMemberOffset("CGameCtnChallenge", "ScriptMetadata") + 0x98;
    const uint16 O_PLAYER_VEHICLE             = GetMemberOffset("CSmPlayer", "Score") + 0xc0;
    const uint16 O_PROFILE_GHOST_VIS          = GetMemberOffset("CGameUserProfile", "Editor_ShowHelp") - 0x94;
    const uint16 O_PROFILE_NAMETAG_VIS        = GetMemberOffset("CGameUserProfile", "Editor_ShowHelp") - 0x78;
    const uint16 O_SCENE_MANAGER_COUNT        = 0x8;
    const uint16 O_SCENE_MANAGERS             = 0x10;
    const uint16 O_TERMINAL_ALT_CAMERA        = GetMemberOffset("CGameTerminal", "GUIPlayer") + 0x10;
    const uint16 O_TERMINAL_BW_CAMERA         = GetMemberOffset("CGameTerminal", "MediaClipPlayer") - 0x2c;
    const uint16 O_TERMINAL_CUR_CAMERA        = GetMemberOffset("CGameTerminal", "GUIPlayer") + 0x14;
    const uint16 O_TERMINAL_GHOST_ENTITY_ID   = GetMemberOffset("CGameTerminal", "MediaAmbianceClipPlayer") + 0x6c;
    const uint16 O_TUNINGS_SLOWMO_DURATION    = 0x3794;
    const uint16 O_UI_CONFIG_GHOST_CLIP_ID    = GetMemberOffset("CGamePlaygroundUIConfig", "SpectatorCamAutoLatitude") - 0x14;
    const uint16 O_UI_CONFIG_SPEC_FLAG        = GetMemberOffset("CGamePlaygroundUIConfig", "SpectatorCamAutoLatitude") - 0x18;
    const uint16 O_VEHICLE_BRAKE_PEDAL        = 0x9c;
    const uint16 O_VEHICLE_FRAGILE            = 0x1370;
    const uint16 O_VEHICLE_LAUNCH_RESPAWNING  = 0x13a4;
    const uint16 O_VEHICLE_MGR_VEHICLES       = 0x910;
    const uint16 O_VEHICLE_REACTOR_DURATION   = 0x13cc;
    const uint16 O_VEHICLE_REACTOR_START_TICK = 0x13c0;
    const uint16 O_VEHICLE_RESPAWN_END_TICK   = 0x12ec;
    const uint16 O_VEHICLE_SLOWMO_END_TICK    = 0x1390;
    const uint16 O_VEHICLE_STAND_RESPAWNING   = 0x1710;
    const uint16 O_VEHICLE_STEER_LIMIT        = 0x1748;
    const uint16 O_VEHICLE_TUNINGS            = 0x88;
    const uint16 O_VEHICLES_DESERT            = 0 * 0x10 + 0x8;
    const uint16 O_VEHICLES_RALLY             = 3 * 0x10 + 0x8;
    const uint16 O_VEHICLES_SNOW              = 1 * 0x10 + 0x8;
    const uint16 O_VEHICLES_STADIUM           = 2 * 0x10 + 0x8;
    const uint16 O_VIS_ENTITY_ID              = 0x0;
    const uint16 O_VIS_STATE_HANDICAPS        = GetMemberOffset("CSceneVehicleVisState", "RaceStartTime") + 0x4;
    const uint16 O_VIS_STATE_ITEM_MODEL_INDEX = 0x8;
    const uint16 O_WRAPPER_OPPONENT_VIS       = GetMemberOffset("CGameUserProfileWrapper", "ProfileOld") + 0x38;

    bool GetBrakePedal(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetFloat(Vehicle, O_VEHICLE_BRAKE_PEDAL) == 1.0f;
    }

    uint GetCheckpointCount(CGameCtnChallenge@ Map) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Map, O_MAP_CP_COUNT);
    }

    CGameControlCamera@ GetControlCamera() {
        if (!Safety::ShouldRun()) {
            return null;
        }

        auto App = cast<CTrackMania>(GetApp());

        auto CameraControl = Dev::GetOffsetNod(App, O_APP_CAMERA_CONTROL);
        if (CameraControl is null) {
            return null;
        }

        auto ActiveCamera = Dev::GetOffsetNod(CameraControl, O_CAMERA_CONTROL_ACTIVE);
        if (ActiveCamera is null) {
            return null;
        }

        return cast<CGameControlCamera>(ActiveCamera);
    }

    CurrentEffects::Camera GetCurrentCamera(CGameTerminal@ Terminal) {
        if (!Safety::ShouldRun()) {
            return CurrentEffects::Camera::Unknown;
        }

        const bool alt = Dev::GetOffsetUint32(Terminal, O_TERMINAL_ALT_CAMERA) == 0;

        const uint cam = Dev::GetOffsetUint32(Terminal, O_TERMINAL_CUR_CAMERA);
        if (cam == 0x2) {
            return alt ? CurrentEffects::Camera::Alt7 : CurrentEffects::Camera::Cam7;
        }

        const bool backwards = Dev::GetOffsetUint32(Terminal, O_TERMINAL_BW_CAMERA) == 1;
        if (backwards) {
            return CurrentEffects::Camera::Backwards;
        }

        switch (cam) {
            case 0x12: return alt ? CurrentEffects::Camera::Alt1 : CurrentEffects::Camera::Cam1;
            case 0x13: return alt ? CurrentEffects::Camera::Alt2 : CurrentEffects::Camera::Cam2;
            case 0x14: return alt ? CurrentEffects::Camera::Alt3 : CurrentEffects::Camera::Cam3;
            default:   return CurrentEffects::Camera::Unknown;
        }
    }

    uint GetEntityId(CSceneVehicleVis@ Vis) {
        if (!Safety::ShouldRun()) {
            return 0x0;
        }

        return Dev::GetOffsetUint32(Vis, O_VIS_ENTITY_ID);
    }

    bool GetFragile(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_FRAGILE) == 1;
    }

    CGameCtnGhost@ GetGhost(CGameGhostScript@ Script) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        auto nod = Dev::GetOffsetNod(Script, O_GHOST_SCRIPT_GHOST);
        if (nod is null) {
            return null;
        }

        return cast<CGameCtnGhost>(nod);
    }

    uint GetGhostsStartTime(CSmArenaRules@ Rules) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Rules, O_ARENA_RULES_GHOSTS_START);
    }

    bool GetGhostVisibility(CGameUserProfile@ Profile) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(Profile, O_PROFILE_GHOST_VIS) == 1;
    }

    uint8 GetHandicaps(CSceneVehicleVisState@ Vis) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return uint8(Dev::GetOffsetUint16(Vis, O_VIS_STATE_HANDICAPS) >> 0x8);
    }

    uint8 GetItemModelIndex(CSceneVehicleVisState@ Vis) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint8(Vis, O_VIS_STATE_ITEM_MODEL_INDEX);
    }

    uint GetLapCount(CSmArenaRules@ Rules) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Rules, O_ARENA_RULES_LAP_COUNT);
    }

    bool GetLaunchRespawning(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_LAUNCH_RESPAWNING) == 1;
    }

    bool GetNametagVisibility(CGameUserProfile@ Profile) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetUint32(Profile, O_PROFILE_NAMETAG_VIS) == 1;
    }

    CurrentEffects::OpponentVis GetOpponentVisibility(CGameUserProfileWrapper@ Wrapper) {
        if (!Safety::ShouldRun()) {
            return CurrentEffects::OpponentVis::Unknown;
        }

        return CurrentEffects::OpponentVis(Dev::GetOffsetUint32(Wrapper, O_WRAPPER_OPPONENT_VIS));
    }

    uint64 GetPointer(CSceneVehicleVis@ Vis) {
        if (!Safety::ShouldRun()) {
            return 0x0;
        }

        return Dev::ForceCast<uint64>(Vis).Get();
    }

    uint GetReactorDuration(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_REACTOR_DURATION);
    }

    uint GetReactorStartTick(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_REACTOR_START_TICK);
    }

    uint GetRespawnEndTick(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_RESPAWN_END_TICK);
    }

    uint GetSlowMoDuration(CMwNod@ Tunings) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Tunings, O_TUNINGS_SLOWMO_DURATION);
    }

    uint GetSlowMoEndTick(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        return Dev::GetOffsetUint32(Vehicle, O_VEHICLE_SLOWMO_END_TICK);
    }

    bool GetStandRespawning(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return false;
        }

        return Dev::GetOffsetInt32(Vehicle, O_VEHICLE_STAND_RESPAWNING) == -1;  // why -1?
    }

    float GetSteerLimit(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return 0.0f;
        }

        return Dev::GetOffsetFloat(Vehicle, O_VEHICLE_STEER_LIMIT);
    }

    CMwNod@ GetTunings(CMwNod@ Vehicle) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        return Dev::GetOffsetNod(Vehicle, O_VEHICLE_TUNINGS);
    }

    CMwNod@ GetVehicle(CSmPlayer@ Player, const uint8 index) {
        if (false
            or index > 4  // stadium, snow, rally, desert
            or !Safety::ShouldRun()
        ) {
            return null;
        }

        return Dev::GetOffsetNod(Player, O_PLAYER_VEHICLE + index * 0x10);
    }

    CMwNod@ GetVehicle(const CurrentEffects::VehicleType type) {
        if (!Safety::ShouldRun()) {
            return null;
        }

        auto Mgr = Dev::GetOffsetNod(GetApp(), O_APP_VEHICLE_MGR);
        if (Mgr is null) {
            return null;
        }

        auto Vehicles = Dev::GetOffsetNod(Mgr, O_VEHICLE_MGR_VEHICLES);
        if (Vehicles is null) {
            return null;
        }

        switch (type) {
            case CurrentEffects::VehicleType::Desert:
                return Dev::GetOffsetNod(Vehicles, O_VEHICLES_DESERT);
            case CurrentEffects::VehicleType::Snow:
                return Dev::GetOffsetNod(Vehicles, O_VEHICLES_SNOW);
            case CurrentEffects::VehicleType::Stadium:
                return Dev::GetOffsetNod(Vehicles, O_VEHICLES_STADIUM);
            case CurrentEffects::VehicleType::Rally:
                return Dev::GetOffsetNod(Vehicles, O_VEHICLES_RALLY);
        }

        return null;
    }

    CGameCtnGhost@ GetViewingGhost(ISceneVis@ Scene, CGamePlaygroundScript@ Script) {
        if (false
            or !Safety::ShouldRun()
            or Script.UIManager is null
            or Script.UIManager.UIAll is null
            or Dev::GetOffsetUint32(Script.UIManager.UIAll, O_UI_CONFIG_SPEC_FLAG) != 6
        ) {
            return null;
        }

        const uint mgrCount = Dev::GetOffsetUint32(Scene, O_SCENE_MANAGER_COUNT);
        if (I_SCENE_GHOST_CLIPS_MGR >= mgrCount) {
            return null;
        }

        NGameGhostClips_SMgr@ Mgr = Dev::ForceCast<NGameGhostClips_SMgr@>(
            Dev::GetOffsetNod(Scene, O_SCENE_MANAGERS + 0x8 * I_SCENE_GHOST_CLIPS_MGR)
        ).Get();
        if (Mgr is null) {
            return null;
        }

        const uint clipId = Dev::GetOffsetUint32(Script.UIManager.UIAll, O_UI_CONFIG_GHOST_CLIP_ID);
        if (int(clipId) < 1) {
            return null;
        }

        const uint bufLength = Dev::GetOffsetUint32(Mgr, O_GHOST_CLIPS_MGR_CLIP_IDS + 0xc);
        if (bufLength == 0) {
            return null;
        }

        const uint bufCapacity = Dev::GetOffsetUint32(Mgr, O_GHOST_CLIPS_MGR_CLIP_IDS + 0x10);
        if (false
            or bufCapacity < bufLength
            or bufCapacity < clipId & 0xfffff
        ) {
            return null;
        }

        auto buf = Dev::GetOffsetNod(Mgr, O_GHOST_CLIPS_MGR_CLIP_IDS);
        if (buf is null) {
            return null;
        }

        uint slot, msb;
        for (uint i = 0; i < bufCapacity; i++) {
            if (i > 100) {  // just in case, for lag
                return null;
            }

            slot = Dev::GetOffsetUint32(buf, (bufCapacity + i) * 4);
            msb = Dev::GetOffsetUint32(buf, slot * 4) & 0xff000000;

            if (clipId == slot + msb) {
                return Mgr.Ghosts[i] !is null ? Mgr.Ghosts[i].GhostModel : null;
            }
        }

        return null;
    }

    uint GetViewingGhostEntityId(CGameTerminal@ Terminal) {
        if (!Safety::ShouldRun()) {
            return 0x0;
        }

        return Dev::GetOffsetUint32(Terminal, O_TERMINAL_GHOST_ENTITY_ID);
    }

    uint GetWaypointCount(ISceneVis@ Scene) {
        if (!Safety::ShouldRun()) {
            return 0;
        }

        const uint mgrCount = Dev::GetOffsetUint32(Scene, O_SCENE_MANAGER_COUNT);
        if (I_SCENE_ARENA_VIS_MGR >= mgrCount) {
            return 0;
        }

        auto Mgr = Dev::GetOffsetNod(Scene, O_SCENE_MANAGERS + 0x8 * I_SCENE_ARENA_VIS_MGR);
        if (Mgr is null) {
            return 0;
        }

        return Dev::GetOffsetUint32(Mgr, O_ARENA_VIS_MGR_WP_COUNT);
    }

    uint[] GetWaypointTimes(CSmArena@ Arena, const string&in name) {
        if (false
            or name.Length == 0
            or !Safety::ShouldRun()
        ) {
            return {};
        }

        auto Replay = cast<CGameCtnReplayRecord>(Dev::GetOffsetNod(Arena, O_ARENA_CURRENT_REPLAY));
        if (false
            or Replay is null
            or Replay.Ghosts.Length == 0
        ) {
            return {};
        }

        CGameCtnGhost@ Ghost;
        for (int i = Replay.Ghosts.Length - 1; i >= 0; i--) {
            if (Replay.Ghosts[i].GhostNickname == name) {
                @Ghost = Replay.Ghosts[i];
                break;
            }
        }

        if (Ghost is null) {
            return {};
        }

        return GetWaypointTimes(Ghost);
    }

    uint[] GetWaypointTimes(CGameCtnGhost@ Ghost) {
        if (!Safety::ShouldRun()) {
            return {};
        }

        const uint bufLen = Dev::GetOffsetUint32(Ghost, O_GHOST_CP_BUFFER + 0x8);
        if (bufLen == 0) {
            return {};
        }

        auto buf = Dev::GetOffsetNod(Ghost, O_GHOST_CP_BUFFER);
        if (buf is null) {
            return {};
        }

        uint[] ret;
        for (uint i = 0; i < bufLen; i++) {
            ret.InsertLast(Dev::GetOffsetUint32(buf, i * 0x8 + 0x4));
        }

        return ret;
    }
}

#endif
