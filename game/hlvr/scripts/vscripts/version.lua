-- Package content: 40b6a3e71b82ae8ee5419fd10135f74b4af9ee2381c47608755a482c751a3448
if not loading_save_file and GlobalSys:CommandLineCheck("-noversioninfo") == false then
    -- Script update date and time
    DebugDrawScreenTextLine(5, GlobalSys:CommandLineInt("-h", 15) - 10, 0, "NoVR Community: dev 2", 255, 255, 255, 255, 999999)
end
