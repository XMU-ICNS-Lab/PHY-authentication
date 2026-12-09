clear all;
clc;

%% select  data of Alice and Eve
load ('T3_a2.mat');
data_Alice = eval('data_1');
load ('T4_a2.mat');
data_Eve = eval('data_1');

x = 1:size(data_Alice,1);

for i = 1 : size(data_Alice,2)
    figure;
    plot(x,data_Alice(:,i),'b');
    hold on
    plot(x,data_Eve(:,i),'r');
    pause
end