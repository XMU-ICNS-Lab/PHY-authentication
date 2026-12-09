%% Alice data

function [RSSI] = send_Alice(H_channel,H_antenas)
P = 10;  % transmit power
[m1,n1] = size(H_channel);
[m2,n2] = size(H_antenas);
avg_noise = 0; % mean
sig_noise = 0.1; % standard deviation
noise = normrnd(avg_noise,sig_noise,m2,n2);
RSSI = repmat(P*H_channel,1,n2).*H_antenas + noise;
end