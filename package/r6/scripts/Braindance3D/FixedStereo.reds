// 3D Braindance Edition: the Fixed 3D settings on Mod Settings' page.
// Nothing reads this class in game: Mod Settings saves it to red4ext\plugins\mod_settings\user.ini when you press Apply,
// and the plugin (braindance3d_framegen.c) reads the file within a second or two. The section is the class's name.
// Output is read when the game starts (braindance3d_autosetup.c) and again when Mod Settings saves it (output_reread in
// braindance3d_framegen.c: Half SBS, Full SBS and Auto switch live); Mod Settings saves it by the value's name.
enum BraindanceOutput {
    Auto = 0,
    HalfSBS = 1,
    FullSBS = 2
}

public class BraindanceFixedStereo {

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Fixed 3D")
    @runtimeProperty("ModSettings.description", "Fixed eye gap and screen distance instead of self-adjusting stereo. Try Immersive with FoV 90. Ctrl+F8 toggles it in game.")
    let Fixed: Bool = false;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Your IPD (mm)")
    @runtimeProperty("ModSettings.description", "The real distance between your eyes. The game's Depth setting scales it: Immersive is true scale.")
    @runtimeProperty("ModSettings.step", "1.0")
    @runtimeProperty("ModSettings.min", "50.0")
    @runtimeProperty("ModSettings.max", "80.0")
    let EyeGapMm: Float = 65.0;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Screen size (%)")
    @runtimeProperty("ModSettings.description", "0% feels like the back row at the 3D cinema (30 m), 100% like the front row (5 m). Past 100% for a real 3D screen near you: 150% is 2 m, 200% is 0.8 m. Slides the SBS pictures, doesn't change depth.")
    @runtimeProperty("ModSettings.step", "5.0")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "200.0")
    let DisplaySize: Float = 50.0;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Output")
    @runtimeProperty("ModSettings.description", "Auto: a glasses-free 3D monitor's own 3D when its software is installed, else full SBS in a window 3x as wide as high (3840x1080), half SBS otherwise. Applies at once, except to or from a 3D monitor's own 3D: restart the game for that.")
    @runtimeProperty("ModSettings.displayValues.Auto", "Auto")
    @runtimeProperty("ModSettings.displayValues.HalfSBS", "Half SBS")
    @runtimeProperty("ModSettings.displayValues.FullSBS", "Full SBS")
    let Output: BraindanceOutput = BraindanceOutput.Auto;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Depth adjustment (%)")
    @runtimeProperty("ModSettings.description", "Extra depth relative to the game's Depth and your IPD. 0 is unchanged, -100 is flat, +100 doubles depth. Alt+F5 less / Alt+F6 more for this session. Apply saves the slider values.")
    @runtimeProperty("ModSettings.step", "5.0")
    @runtimeProperty("ModSettings.min", "-100.0")
    @runtimeProperty("ModSettings.max", "200.0")
    let DepthPercent: Float = 0.0;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Convergence adjustment (%)")
    @runtimeProperty("ModSettings.description", "Adjusts the fixed screen-plane distance. 0 uses Screen size; negative is nearer, positive farther. Alt+F3 less / Alt+F4 more for this session. Apply saves the slider values.")
    @runtimeProperty("ModSettings.step", "5.0")
    @runtimeProperty("ModSettings.min", "-90.0")
    @runtimeProperty("ModSettings.max", "300.0")
    let ConvergencePercent: Float = 0.0;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Aiming depth (%)")
    @runtimeProperty("ModSettings.description", "Depth retained while aiming down sights. 20 gives modest depth; 0 restores the game's flat aiming. Fixed 3D must be enabled.")
    @runtimeProperty("ModSettings.step", "5.0")
    @runtimeProperty("ModSettings.min", "0.0")
    @runtimeProperty("ModSettings.max", "50.0")
    let ADSDepthPercent: Float = 20.0;

    @runtimeProperty("ModSettings.mod", "3D Braindance Edition")
    @runtimeProperty("ModSettings.displayName", "Reset 3D adjustments to defaults")
    @runtimeProperty("ModSettings.description", "Switch on to reset depth, convergence, aiming depth, IPD and screen size, then Apply. Keeps your output format and Fixed 3D switch. Alt+F7 resets them for this session.")
    let ResetToDefaults: Bool = false;
}

// Consume the reset switch in the menu, updating the real variables before Apply.
// Existing Mod Settings notifications refresh each slider; the output choice is untouched.
@addField(ModStngsMainGameController)
private let braindanceResetBusy: Bool;

@wrapMethod(ModStngsMainGameController)
public func OnModVariableChangeRequested(groupPath: CName, varName: CName) -> Void {
    if !this.braindanceResetBusy && Equals(groupPath, n"/mods/3D Braindance Edition/BraindanceFixedStereo") && Equals(varName, n"ResetToDefaults") {
        this.braindanceResetBusy = true;
        let vars = ModSettings.GetVars(n"3D Braindance Edition", n"None");
        let resetRequested: Bool = false;
        for v in vars {
            if Equals(v.GetName(), n"ResetToDefaults") {
                let flag = v as ModConfigVarBool;
                if IsDefined(flag) {
                    resetRequested = flag.GetValue();
                    flag.SetValue(false);
                }
            }
        }
        if resetRequested {
            for v in vars {
                let slider = v as ModConfigVarFloat;
                if IsDefined(slider) {
                    slider.SetValue(slider.GetDefaultValue());
                }
            }
        }
        this.braindanceResetBusy = false;
    }
    wrappedMethod(groupPath, varName);
}
