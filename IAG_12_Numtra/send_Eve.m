%% Eve data

function [RSSI] = send_Eve(H_channel,H_antenas)
P = 10;  % transmit power
[m1,n1] = size(H_channel);
[m2,n2] = size(H_antenas);
avg_noise = 0;
sig_noise = 0.1;
noise = normrnd(avg_noise,sig_noise,m2,n2);
RSSI = repmat(P*H_channel,1,n2).*H_antenas + noise;
end