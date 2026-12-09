%% experiment distance

clear all;
clc;

Num_transmitter = 5; 
T = zeros(Num_transmitter,2);

T(1,:) = [3.4, 4.5];
T(2,:) = [4.5, 6.6];
T(3,:) = [7.0, 0.8];
T(4,:) = [7.2, 4.3];
T(5,:) = [8.1, 6.5];

distance = zeros(Num_transmitter, Num_transmitter);

table = combntns(1:Num_transmitter,2);
for index = 1:size(table,1)
    distance(table(index,1),table(index,2)) = sqrt((T(table(index,1),1)-T(table(index,2),1))^2 ...
        +(T(table(index,1),2)-T(table(index,2),2))^2);
end

save distance.mat distance


