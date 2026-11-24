clear; close all; clc;

%%
% DIR = 'plots/second-order-pareto/';
DIR = 'plots/second-order-pareto-warm1e3/';
% DIR = 'plots/verify/';
% DIR = 'plots/second-order-pareto-cold5/';
names = dir(DIR);
names(1:2) = [];

fval = zeros(numel(names), 1);
iter = zeros(numel(names), 1);
torque = zeros(numel(names), 1);
cost = zeros(numel(names), 1);
funccount = zeros(numel(names), 1);
time = zeros(numel(names), 1);

%%
for iName = 1:numel(names)
    optHist = load([DIR, names(iName).name, '/OptimizationHistory.mat']).OptimizationHistory;
    % fOpt = vertcat(optHist.firstorderopt);
    % indMin = find(fOpt < 1e-3, 1, "first");
    % if isempty(indMin)
    %     indMin = length(optHist);
    % end
    % optHist = optHist(1:indMin);

    fval(iName) = optHist(end).fval;
    cost(iName) = optHist(end).Responses(3).Value;
    torque(iName) = optHist(end).Responses(14).Value;
    iter(iName) = optHist(end).iteration;
    funccount(iName) = optHist(end).funccount;
    time(iName) = optHist(end).TimeElapsed;
end

% %% load initial optmization value also
InitialOptimizationHistory = load("plots/second-order/OptimizationHistory.mat").OptimizationHistory;
iterInit =          vertcat(InitialOptimizationHistory.iteration);
fvalInit =          vertcat(InitialOptimizationHistory.fval);
firstorderoptInit = vertcat(InitialOptimizationHistory.firstorderopt);
stepsizeInit =      vertcat(InitialOptimizationHistory.stepsize);
T = table(iterInit, fvalInit, firstorderoptInit, stepsizeInit, 'VariableNames', {'iter', 'fval', 'firstorderopt', 'stepsize'});
writetable(T, "plots/SecondOrder.txt");

% %% add to all values if initial values should be included
% fval(end+1) = InitialOptimizationHistory(end).fval;
% cost(end+1) = InitialOptimizationHistory(end).Responses(3).Value;
% torque(end+1) = InitialOptimizationHistory(end).Responses(14).Value;
% iter(end+1) = InitialOptimizationHistory(end).iteration;
% time(end+1) = InitialOptimizationHistory(end).TimeElapsed;
% funccount(end+1) = InitialOptimizationHistory(end).funccount;

%%
[~ , ind] = sort(torque);
fval = fval(ind);
cost = cost(ind);
torque = torque(ind);
iter = iter(ind);
time = time(ind);
funccount = funccount(ind);

SumTimeHours = sum(time)/3600;

%%
figure
scatter(torque, cost)
%%
saveTable = table(cost, fval, torque, iter, funccount);
writetable(saveTable, "plots/Pareto2nd.txt")
