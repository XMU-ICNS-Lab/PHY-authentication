function [data_Alice,data_Eve] = data_generate(Num_alldata, ...
                                                   Num_landmark, ...
                                                   Num_antenas, ...
                                                   H_Alice2Landmark, ...
                                                   H_Eve2Landmark, ...
                                                   H_Landmark2antenas)
data_Alice = zeros(Num_alldata,Num_landmark*Num_antenas);
data_Eve = zeros(Num_alldata,Num_landmark*Num_antenas);
for i = 1:Num_alldata
    RSSI = send_Alice(H_Alice2Landmark,H_Landmark2antenas);
    for j = 1:Num_landmark
    data_Alice(i,(j-1)*Num_antenas+1:j*Num_antenas) = RSSI(j,1:Num_antenas);
    end
    RSSI = send_Eve(H_Eve2Landmark,H_Landmark2antenas);
    for j = 1:Num_landmark
    data_Eve(i,(j-1)*Num_antenas+1:j*Num_antenas) = RSSI(j,1:Num_antenas);
    end
end