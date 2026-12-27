/mob/dead/observer/Logout()
	if (client)
		client.tgui_panel?.clear_dead_popup()

	if(observetarget && ismob(observetarget))
		cleanup_observe()
	..()
	spawn(0)
		if(src && !key)	//we've transferred to another mob. This ghost should be deleted.
			qdel(src)
