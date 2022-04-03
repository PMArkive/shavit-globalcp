/* -- Save checkpoints to gA_GlobalCheckpoints -- */
void OnCheckpointCacheSaved(int client, cp_cache_t cache) {
        global_cp_cache_t checkpoint;
	checkpoint.cpcache = cache;

	// clone handles
	if (cache.aFrames)
		checkpoint.cpcache.aFrames = cache.aFrames.Clone();
	if (cache.aEvents)
		checkpoint.cpcache.aEvents = cache.aEvents.Clone();
	if (cache.aOutputWaits)
		checkpoint.cpcache.aOutputWaits = cache.aOutputWaits.Clone();
	if (cache.customdata)
		checkpoint.cpcache.customdata = view_as<StringMap>(CloneHandle(cache.customdata));
	
	// no need to preserve it, load all cps from the menu and switch to practice mode or stop timer
	checkpoint.cpcache.iSteamID = -1;

	GetClientName(client, checkpoint.sPlayerName, sizeof(checkpoint.sPlayerName));
	checkpoint.iCheckpointNumber = gI_CheckpointsSaved + 1;
	checkpoint.iSaveTime = GetTime();

	gA_GlobalCheckpoints.PushArray(checkpoint);
	gI_CheckpointsSaved++;
}

/* -- Teleport the player to the global checkpoint that is selected -- */
bool TeleportToGlobalCheckpoint(int client, int index) {
	if (Shavit_IsPaused(client)) {
		CPrintToChat(client, "%T", "GCPTimerResume", client);

		return false;
	}

	global_cp_cache_t checkpoint;
	gA_GlobalCheckpoints.GetArray(index - 1, checkpoint, sizeof(checkpoint));
	
	Shavit_LoadCheckpointCache(client, checkpoint.cpcache, 0, sizeof(cp_cache_t));
	Shavit_ResumeTimer(client);

	return true;
}

/* -- Save the global checkpoint to the client's checkpoint menu -- */
bool SaveGlobalCheckpointForPlayer(int client, int index) {
	if (Shavit_IsPaused(client)) {
		CPrintToChat(client, "%T", "GCPTimerResume", client);

		return false;
	} else if (Shavit_GetTotalCheckpoints(client) == GetMaxCPs(client)) {
		CPrintToChat(client, "%T", "GCPFull", client);

		return false;
	}

	global_cp_cache_t checkpoint;
	gA_GlobalCheckpoints.GetArray(index - 1, checkpoint, sizeof(checkpoint));

	Shavit_SetCheckpoint(client, -1, checkpoint.cpcache, sizeof(cp_cache_t), false);
	Shavit_SetCurrentCheckpoint(client, Shavit_GetTotalCheckpoints(client));
	
	return true;
}

/* -- Save a customized checkpoint -- */
int SaveLocation(int client, char sSavelocInfo[9][8]) {
	int iStyle = Shavit_GetBhopStyle(client);
	global_cp_cache_t checkpoint;

	for (int i = 0; i < 3; i++) {
		checkpoint.cpcache.fPosition[i] = StringToFloat(sSavelocInfo[i]);
		checkpoint.cpcache.fAngles[i] = StringToFloat(sSavelocInfo[i + 3]);
		checkpoint.cpcache.fVelocity[i] = StringToFloat(sSavelocInfo[i + 6]);
	}
	
	checkpoint.cpcache.iMoveType = MOVETYPE_WALK;
	checkpoint.cpcache.fGravity = Shavit_GetStyleSettingFloat(iStyle, "gravity");
	checkpoint.cpcache.fSpeed = Shavit_GetStyleSettingFloat(iStyle, "timescale") * Shavit_GetStyleSettingFloat(iStyle, "speed");

	ScaleVector(checkpoint.cpcache.fVelocity, 1 / checkpoint.cpcache.fSpeed);

	checkpoint.cpcache.iFlags = GetEntityFlags(client) & ~(FL_ATCONTROLS|FL_FAKECLIENT);

	Shavit_SaveSnapshot(client, checkpoint.cpcache.aSnapshot);
	checkpoint.cpcache.aSnapshot.bTimerEnabled = false;

	Shavit_SetCheckpoint(client, -1, checkpoint.cpcache);
	Shavit_SetCurrentCheckpoint(client, Shavit_GetTotalCheckpoints(client));

	GetClientName(client, checkpoint.sPlayerName, sizeof(checkpoint.sPlayerName));
	checkpoint.iCheckpointNumber = gI_CheckpointsSaved + 1;
	checkpoint.iSaveTime = GetTime();

	gA_GlobalCheckpoints.PushArray(checkpoint);
	gI_CheckpointsSaved++;

	return Shavit_GetTotalCheckpoints(client);
}