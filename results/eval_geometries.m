clc; clear all; close all;
restoredefaultpath

addpath(genpath("../"));
%%

DIR = 'plots/second-order-pareto/';
folders = dir(DIR);
folders(1:2) = [];

folders(end+1).name = '../../plots/second-order/';

%%
for iOpt = 1:numel(folders)
    close all
    OptimizationHistory = load([DIR, folders(iOpt).name, '/OptimizationHistory.mat']).OptimizationHistory;
    torque = OptimizationHistory(end).Responses(14).Value;
    opts.MA = OptimizationHistory(end).Parameters(8).Value;
    iter = OptimizationHistory(end).iteration;
    srfName = ['/RotorOpt' num2str(iter) '.txt'];

    [srfRotor, regionsRotor, boundariesRotor, paramsRotor, magRotor] = GEO_IPMrotor_V_1(MA=opts.MA, POLES=4, preview=false);
    srfRotor = [DIR, folders(iOpt).name, srfName];
    % Discretization
    Rotor = IGA_RegionMagnetic([4, 4], [2,2], 0.035);
    Rotor.importSurface(srfRotor, regionsRotor, boundariesRotor);
    % Materials
    Rotor.resetMaterials();
    RotorCore = MAT_M27(Rotor, 1);
    RotorAir = MAT_Air(Rotor, 2);
    MA1 = @(x)(pi/2-deg2rad(x/2)+pi/4);
    MA2 = @(x)(-pi/2+deg2rad(x/2)+pi/4);
    RotorMagnet1 = MAT_Magnet(Rotor, 3, MA1(opts.MA), "Remanence", 1);
    RotorMagnet2 = MAT_Magnet(Rotor, 4, MA2(opts.MA), "Remanence", 1);
    % Boundary Conditions
    Rotor.resetBoundaryConditions()
    IGA_BCdirichlet(Rotor, 1);
    IGA_BCantiPeriodic(Rotor, 3, 4);
    
    % Stator
    [srfStator, regionsStator, boundariesStator, paramsStator] = GEO_DISstator_2(preview=false);
    % Discretization
    Stator = IGA_RegionMagnetic([3, 3], [2,2], 0.035);
    Stator.importSurface(srfStator, regionsStator, boundariesStator);
    % Materials
    Stator.resetMaterials();
    StatorCore = MAT_M27(Stator, 1);
    StatorAir = MAT_Air(Stator, 2);
    StatorWindings = MAT_Copper(Stator, 3:14);
    %
    Stator.resetBoundaryConditions()
    IGA_BCdirichlet(Stator, 1);
    IGA_BCantiPeriodic(Stator, 3, 4);
    
    %
    phaseDefU(1).Regions = 3;         phaseDefU(1).Direction = 1;
    phaseDefU(2).Regions = 4;         phaseDefU(2).Direction = 1;
    phaseDefU(3).Regions = 5;         phaseDefU(3).Direction = 1;
    phaseDefU(4).Regions = 6;         phaseDefU(4).Direction = 1;
    
    phaseDefV(1).Regions = 11;        phaseDefV(1).Direction = 1;
    phaseDefV(2).Regions = 12;        phaseDefV(2).Direction = 1;
    phaseDefV(3).Regions = 13;        phaseDefV(3).Direction = 1;
    phaseDefV(4).Regions = 14;        phaseDefV(4).Direction = 1;
    
    phaseDefW(1).Regions = 7;         phaseDefW(1).Direction = -1;
    phaseDefW(2).Regions = 8;         phaseDefW(2).Direction = -1;
    phaseDefW(3).Regions = 9;         phaseDefW(3).Direction = -1;
    phaseDefW(4).Regions = 10;        phaseDefW(4).Direction = -1;
    
    nWind = 35;
    phase0 = 0;
    I0 = 3;
    pp = 2;
    
    StatorWindings.resetExcitations();
    PhaseU = EXC_CurrentSine(StatorWindings, phaseDefU, I0, pp, 0, phase0, "NumberWindings", nWind);
    PhaseV = EXC_CurrentSine(StatorWindings, phaseDefV, I0, pp, -2/3*pi, phase0, "NumberWindings", nWind);
    PhaseW = EXC_CurrentSine(StatorWindings, phaseDefW, I0, pp, 2/3*pi, phase0, "NumberWindings", nWind);
    
    Coupling = CPL_HarmonicMortaring(Rotor, 2, Stator, 2);
    
    nharm = 26;
    mult = paramsRotor.POLES;
    % Sinus and Cosinus values: 2, 6, 10, 14, ...
    SinValues = mult/2:mult:mult*nharm;
    CosValues = mult/2:mult:mult*nharm;
    Coupling.setHarmonics("manual", "SinValues", SinValues,"CosValues", CosValues);
    
    Motor = PMSM_MotorClass(Rotor, Stator, Coupling);

    %
    Motor.plotGeometry()
    xlim([0, 0.055]);
    ylim([0, 0.055]);
    axis off
    ax = gca;
    exportgraphics(gcf, ['plots/rotorpics/Pareto' num2str(matlab.lang.makeValidName(string(torque))) '.pdf'], ContentType="vector")
    exportgraphics(gcf, ['plots/rotorpics/Pareto' num2str(matlab.lang.makeValidName(string(torque))) '.png'])

end










