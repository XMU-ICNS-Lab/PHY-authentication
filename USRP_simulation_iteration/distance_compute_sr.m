%% simulation distance
clear all;
clc;


fade_Alice2Landmark = [0.9;0.7;0.6;0.3;0.1;0.8;0.5;0.2];
fade_Eve2Landmark = [0.89;0.69;0.585;0.28;0.075;0.77;0.465;0.16];


Alice_landmark = [20;60;80;140;200;40;90;160];
Eve_landmark = Alice_landmark.*(fade_Eve2Landmark./fade_Alice2Landmark).^(1/4);

%% compute Alice_landmark¡¢Eve_landmark with given p_r/p_Alice and p_r/p_Eve£¬
p_r = ones(1,8)'; %transmit power
p_Alice = fade_Alice2Landmark;
p_Eve = fade_Eve2Landmark;
d_0 = 100;
lamda = 4;
d_Alice = ((4*pi*d_0/lamda).*(p_Alice./p_r)).^(1/4).*d_0;
d_Eve_1 = ((4*pi*d_0/lamda).*(p_Eve ./p_r)).^(1/4).*d_0;
d_Eve_2 = d_Alice.*(fade_Eve2Landmark./fade_Alice2Landmark).^(1/4);


