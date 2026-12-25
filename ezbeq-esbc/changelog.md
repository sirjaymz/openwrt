changelog.md ezbeq-esbc

Dec.25.2026 ~1:30p -6UTC
PKG_9

Removed - Pre-Seeded Database - No matter what I tried, it still takes the system 20-30 minutes to process all the entries anyway.
Removed from Makefile
	$(INSTALL_DATA) ./files/.ezbeq/database.json $(1)/.ezbeq/database.json
    $(INSTALL_DATA) ./files/.ezbeq/ezbeq.db  $(1)/.ezbeq/ezbeq.db
    $(INSTALL_DATA) ./files/.ezbeq/version.txt  $(1)/.ezbeq/version.txt
    Files deleted - 24mb.apk file back down to reasonable 6.4mb    

Dec.25.2026 ~10a
PKG_8

New - Created a Script to intial setup. Need to create a process flow with flag files. allot more to do on this.
New - Added Pre-Seeded Database from web. If there is no database, it takes 20+ minutes to create all records in ezbeq.db from database.json/version.text
        - System looks like it does NOT work. Webpage does NOT load anything because little 580mhz processor is doing all it can to add records to db.
        - To significantly lower this load time, added a full db from 12/24/2026. 16000 records. Spent hours troubleshooting with Claude to recognize this.
Fixed - Moved all ezbeq files into /.ezbeq directory. 


Dec.17.2026
PKG_7

Renamed ezbeq.example.wildwoodredeux.yml to ezbeq.example.wwr.yml


Dec.15.2026
PKG_6

Full on functional release. it COMPILES - IT's ALIVE





PKG_1_to_5
Experimental Only