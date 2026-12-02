clear; close all; clc;

%%
FirstOrder = load("plots/first-order/OptimizationHistory.mat").OptimizationHistory;
FirstOrder(1) = [];
iter = vertcat(FirstOrder.iteration);
fval = vertcat(FirstOrder.fval);
firstorderopt = vertcat(FirstOrder.firstorderopt);
stepsize = vertcat(FirstOrder.stepsize);
T = table(iter, fval, firstorderopt, stepsize);
writetable(T, "plots/FirstOrder.txt");
SecondOrder = load("plots/second-order/OptimizationHistory.mat").OptimizationHistory;
SecondOrder(1) = [];
iter = vertcat(SecondOrder.iteration);
fval = vertcat(SecondOrder.fval);
firstorderopt = vertcat(SecondOrder.firstorderopt);
stepsize = vertcat(SecondOrder.stepsize);
T = table(iter, fval, firstorderopt, stepsize);
writetable(T, "plots/SecondOrder.txt");

%%
FirstOrder = load("plots/first-order/OptimizationHistory.mat").OptimizationHistory;
FirstOrder(1) = [];
FirstOrder1 = FirstOrder(1:81);
FirstOrder2 = FirstOrder(81:end);

SecondOrder = load("plots/first-second-order/OptimizationHistory.mat").OptimizationHistory;
SecondOrder(1) = [];


%%
iter1 = vertcat(FirstOrder1.iteration);
fval1 = vertcat(FirstOrder1.fval);
firstorderopt1 = vertcat(FirstOrder1.firstorderopt);
iter2 = vertcat(FirstOrder2.iteration);
fval2 = vertcat(FirstOrder2.fval);

iter = vertcat(SecondOrder.iteration) + 80;
fval = vertcat(SecondOrder.fval);
firstorderopt = vertcat(SecondOrder.firstorderopt);
firstorderopt(1) = firstorderopt1(end);
stepsize = vertcat(SecondOrder.stepsize);

%%
figure(1);
clf
hold on
plot(iter1, fval1)
plot(iter2, fval2)
plot(iter, fval)

t1 = table(iter1, fval1);
t2 = table(iter2, fval2);
t3 = table(iter, fval, firstorderopt, stepsize);

writetable(t1, "plots/FirstOrder1.txt");
writetable(t2, "plots/FirstOrder2.txt");
writetable(t3, "plots/SecondOrder2_80.txt");

mins = (FirstOrder1(end).TimeElapsed + SecondOrder(end).TimeElapsed)/60
%%
figure
hold on
plot(iter1, firstorderopt1);
plot(iter, firstorderopt)