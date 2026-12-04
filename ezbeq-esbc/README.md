"A simple web browser for beqcatalogue which integrates with minidsp-rs for local remote control of a minidsp, HTP-1, StormAudio processor or other supported DSP." per 3ll3d00d

This version of ezbeq is for use in Openwrt (openwrt.org) and the use of Embedded Single Board Computers, i.e. ezbeq-esbc.
The ability to reuse the minidsp WI_DG, with ezbeq and minidsp-rs built in (flashed).  
Also, since the minidsp-rs already supports the official minidsp console software, this should be a drop-in replacement.

Why did I make this... 
minidsp.com actually uses OpenWrt 15.05.01 (Chaos Calmer) source code, R49610 for their office firmware builds, such as "Wi-DG_v0.9.6.bin" etc.. 
I asked for a copy of their source, they flat out denied my request. 
https://www.minidsp.com/community/threads/widg-source-code-available.23944/

So here we are.. I don't know that I need their source code ... though it would be nice...


WI_DG is one device, but you can really just compile this for any embedded router, that has a USB port on it to connect to a hub or directly to the minidsp 2x4 HD or other supported devices and should be able to get it working. 


Of course the disclaimers...

Who says you can't teach an ol'dog new tricks. I am new to Openwrt programming, but not unaware. I know enough to GSD, but not enough to fix all the things...

USE AT YOUR OWN RISK, NO WARRANTY IMPLIED OR INTENDED
FOLLOW THE LICENSE AGREEMENTS

Plans...
As more refinements occur, the re-flash back to factory option will come available. 
Still trying to find a simple, straight to the point, file editor so changing ezbeq.yml and config.toml are easily accessible.

ChatGPT and Claude.ai have assisted me with getting this far.. so i never claim to have written all of this. 


Huge thanks 3ll3d00d and mrene for releasing their code and actually making this possible, and to the many others over the years of making our Home Theater hobby fun.

