-- Package content: e37c6673c4495eb069b24d5242def89eed845edff767e5d284ef4cdec1a865c2
if not loading_save_file and GlobalSys:CommandLineCheck("-noversioninfo") == false then
    -- Script update date and time
    DebugDrawScreenTextLine(5, GlobalSys:CommandLineInt("-h", 15) - 10, 0, "NoVR Community: main 5", 255, 255, 255, 255, 999999)
end
