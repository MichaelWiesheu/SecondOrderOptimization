clc; clear all; close all;
restoredefaultpath

addpath(genpath("../"));

%%
[srfRotor, regionsRotor, boundariesRotor, paramsRotor, magRotor] = GEO_IPMrotor_V_1(MA=150, POLES=4, preview=false);
% Discretization
% Rotor = IGA_RegionMagnetic_OPT_2nd([1, 1], [2,2], 0.035);
Rotor = IGA_RegionMagnetic_OPT_2nd([4, 4], [2,2], 0.035);
Rotor.importSurface(srfRotor, regionsRotor, boundariesRotor);
% Materials
Rotor.resetMaterials();
RotorCore = MAT_M27_2nd(Rotor, 1);
RotorAir = MAT_Air_2nd(Rotor, 2);
RotorMagnet1 = MAT_Magnet_OPT_2nd(Rotor, 3, magRotor(1), "Remanence", 1, "AngleFunction", @(x)(pi/2-deg2rad(x/2)+pi/4), "AngleParameter", "MA");
RotorMagnet2 = MAT_Magnet_OPT_2nd(Rotor, 4, magRotor(2), "Remanence", 1, "AngleFunction", @(x)(-pi/2+deg2rad(x/2)+pi/4), "AngleParameter", "MA");
% Boundary Conditions
Rotor.resetBoundaryConditions()
IGA_BCdirichlet(Rotor, 1);
IGA_BCantiPeriodic(Rotor, 3, 4);

%% Stator
[srfStator, regionsStator, boundariesStator, paramsStator] = GEO_DISstator_2(preview=false);
% Discretization
% Stator = IGA_RegionMagnetic_OPT_2nd([1, 1], [2,2], 0.035);
Stator = IGA_RegionMagnetic_OPT_2nd([3, 3], [2,2], 0.035);
Stator.importSurface(srfStator, regionsStator, boundariesStator);
% Materials
Stator.resetMaterials();
StatorCore = MAT_M27_2nd(Stator, 1);
StatorAir = MAT_Air_2nd(Stator, 2);
StatorWindings = MAT_Copper_2nd(Stator, 3:14);
%
Stator.resetBoundaryConditions()
IGA_BCdirichlet(Stator, 1);
IGA_BCantiPeriodic(Stator, 3, 4);

%%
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
PhaseU = EXC_CurrentSine_OPT_2nd(StatorWindings, phaseDefU, I0, pp, 0, phase0, "NumberWindings", nWind);
PhaseV = EXC_CurrentSine_OPT_2nd(StatorWindings, phaseDefV, I0, pp, -2/3*pi, phase0, "NumberWindings", nWind);
PhaseW = EXC_CurrentSine_OPT_2nd(StatorWindings, phaseDefW, I0, pp, 2/3*pi, phase0, "NumberWindings", nWind);

%% Coupling
Coupling = CPL_HarmonicMortaring_OPT_2nd(Rotor, 2, Stator, 2);
Coupling.setHarmonics("automatic", "SymmetryType", "antiperiodic");
% 
% % nharm = 26;
% % mult = paramsRotor.POLES;
% % % Sinus and Cosinus values: 2, 6, 10, 14, ...
% % SinValues = mult/2:mult:mult*nharm;
% % CosValues = mult/2:mult:mult*nharm;
% % Coupling.setHarmonics("manual", "SinValues", SinValues,"CosValues", CosValues);

%%
Rotor.resetOptimizationResponses();
Rotor.resetOptimizationParameters();
Rotor.addOptimizationResponse("Torque");

Rotor.addOptimizationResponse("SurfaceSmoothness");
Rotor.addOptimizationResponse("Cost");

% Rotor.setGeometryFunction(@GEO_IPMrotor_V_1);
Rotor.setGeometryFunction(@GEO_IPMrotor_V_1_weights);
Rotor.addGeometryConstraintFunction("RotorConstraints", @GEO_IPMrotor_V_1_constr);

Rotor.addOptimizationParameter("DMAG", 30e-3, 20e-3, 40e-3);
Rotor.addOptimizationParameter("DSLIT5", 1e-3, 0.5e-3, 6e-3);
Rotor.addOptimizationParameter("DSLIT6", 2e-3, 1.5e-3, 8e-3);
Rotor.addOptimizationParameter("LSLIT1", 6.4e-3, 1e-3, 8e-3);
Rotor.addOptimizationParameter("LSLIT2", 4.3e-3, 1e-3, 8e-3);
Rotor.addOptimizationParameter("MH", 4e-3, 1.5e-3, 10e-3);
Rotor.addOptimizationParameter("MW", 22e-3, 10e-3, 27e-3);
Rotor.addOptimizationParameter("MA", 150, 100, 160);
Rotor.addOptimizationParameter("RA1", 144, 130, 170);
Rotor.addOptimizationParameter("RA2", 166, 150, 179);
Rotor.addOptimizationParameter("RS", 1e-3, 1e-3, 4e-3);

Rotor.addOptimizationParameter("RW2", 1e-3, 5e-4, 4e-3);
Rotor.addOptimizationParameter("RW3", 1e-3, 5e-4, 4e-3);
Rotor.addOptimizationParameter("RW4", 1e-3, 5e-4, 2e-3);
Rotor.addOptimizationParameter("RW5", 1e-3, 5e-4, 2e-3);
Rotor.addOptimizationParameter("WMAG", 4e-3, 3e-3, 8e-3);

optiPoints =    {367, 368, 369, 370, 371, 372, 373, 374, 375, 376, 354, 394, 395, 396, 397, 392, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 331, 334};
optiPointsSym = {246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 233, 273, 274, 275, 276, 271, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 282, 333};

for iPoint = 1:numel(optiPoints)
    Rotor.addOptimizationControlPointOffset("CP"+num2str(iPoint), [optiPoints{iPoint}, optiPointsSym{iPoint}],"r", 0, -1.5e-3, 0)
end


%%
Stator.resetOptimizationResponses();
Stator.resetOptimizationParameters();

Stator.addOptimizationResponse("Torque");

Stator.addOptimizationParameter("Phase0", 0, -deg2rad(20), deg2rad(20));


Coupling.resetOptimizationResponses();
Coupling.addOptimizationResponse("Torque");
Coupling.addOptimizationResponse("TorqueSTD");
Coupling.addOptimizationResponse("TorqueMEAN");

%%
Motor = PMSM_MotorClass_OPT_2nd(Rotor, Stator, Coupling);
Motor.OptimizationAngles = deg2rad([0:1:29]);
% Motor.OptimizationAngles = deg2rad([0, 10]);
Motor.NewtonTolerance = 1e-16;

%%
Motor.resetOptimizationConstraints();
Motor.resetOptimizationObjectives();

Motor.addOptimizationObjective("Cost", 1);
Motor.addOptimizationObjective("TorqueSTD", 100);
Motor.addOptimizationObjective("SurfaceSmoothness", 1e4);

Motor.addOptimizationConstraint("TorqueMEAN", ">", 2.3/4, 100);

Motor.addOptimizationConstraint("RotorConstraints1", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints2", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints3", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints4", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints5", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints6", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints7", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints8", "<", 0)
Motor.addOptimizationConstraint("RotorConstraints9", "<", 0)

%%
x0norm = (vertcat(Motor.OptimizationParameters.Init)-Motor.LowerBounds)./(Motor.UpperBounds-Motor.LowerBounds);
% rng(42);
% x0norm = x0norm + rand(size(x0norm))*0.05;

[f0, gradf0] = Motor.objective_function(x0norm);

lambda.ineqnonlin = zeros(Motor.NumberOptimizationConstraints, 1);

H_ana = Motor.hessian_objectives(x0norm, lambda);

%%
DiagonalityError = norm(H_ana-H_ana', 'fro')/norm(H_ana, 'fro');

%%
% H_num = zeros(size(H_ana));
% steps = (Motor.UpperBounds - Motor.LowerBounds)*1e-4;
% 
% for iParam = 1:numel(x0norm)
%     Step = steps(iParam);
%     x1norm = x0norm;
%     x1norm(iParam) = x1norm(iParam) + Step;
% 
%     [~, gradf1] = Motor.objective_function(x1norm);
%     H_num(:, iParam) = (gradf1-gradf0)'/Step;
%     iParam
% end

%%
% DiagonalityErrorNum = norm(H_num-H_num', 'fro')/norm(H_num, 'fro');
% 
% RelativeError = norm(H_ana-H_num, 'fro')/norm(H_ana, 'fro');


%% convergence check
rng(42)
d = rand(size(x0norm));
hs = logspace(-1, -7, 13);
E = zeros(size(hs));
E1st = zeros(size(hs));

for ih = 1:numel(hs)
    h = hs(ih);
    x1norm = x0norm + h*d;
    f1 = Motor.objective_function(x1norm);
    E(ih) = norm(f1 - f0 - h*gradf0'*d - 0.5*h^2*d'*H_ana*d);
    E1st(ih) = norm(f1 - f0 - h*gradf0'*d);
end

%%

figure(3)
clf
hold on
plot(hs, E)
plot(hs, E1st, "LineStyle", "--");
plot(hs, 1e2*hs.^3)
plot(hs, 5e1*hs.^2)
grid on
set(gca, 'XScale', 'log')
set(gca, 'YScale', 'log')
xlim([1e-7,1e-1])

%%

deg2 = (5e1*hs.^2)';
deg3 = (1e2*hs.^3)';
steps = hs';
Err2 = E';
Err1 = E1st';

T = table(steps, Err1, Err2, deg2, deg3);

% writetable(T, "TaylorTest.txt");
