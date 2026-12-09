clc;clear all

%% 系统假设Alice、Eve、5个Landmark、Bob
num_landmark = [1;2;3;4;5;6]; 
Num_antenas = 8;

%% Channel attenuation vector of Alice/Eve
fade_Alice2Landmark = [0.9;0.7;0.6;0.3;0.1;0.8;0.5;0.2];
fade_Eve2Landmark = [0.89;0.69;0.585;0.28;0.075;0.77;0.465;0.16];

fading_antenas = 0.8; 

Num_alldata = 2000;


%% Parameters setting
Num_trData = 100;         % Number of training data
Num_timeSlot = 400;       % Number of timeslot
Num_cycle = 100;            % Number of cycle

%% Model updating cycle
Num_renew = 200;

%% Number of iteration
num_iter = 30;

%% Initialization
data_record_comCost_iag = zeros(1,size(num_landmark,1));
data_record_cpCost_iag = zeros(1,size(num_landmark,1));
data_record_error_false_iag = zeros(1,size(num_landmark,1));
data_record_error_miss_iag = zeros(1,size(num_landmark,1));

data_record_comCost_dfw = zeros(1,size(num_landmark,1));
data_record_cpCost_dfw = zeros(1,size(num_landmark,1));
data_record_error_false_dfw = zeros(1,size(num_landmark,1));
data_record_error_miss_dfw = zeros(1,size(num_landmark,1));

data_record_comCost_fw = zeros(1,size(num_landmark,1));
data_record_cpCost_fw = zeros(1,size(num_landmark,1));
data_record_error_false_fw = zeros(1,size(num_landmark,1));
data_record_error_miss_fw = zeros(1,size(num_landmark,1));

for n=1:Num_cycle
    
    %% Start
    datestr(now)
    
    for count = 1:size(num_landmark)
        
        Num_landmark = num_landmark(count);
        %% Channel Attenuation Vector and Antenna Attenuation Matrix
        H_Alice2Landmark = fade_Alice2Landmark(1:Num_landmark,:);
        H_Eve2Landmark = fade_Eve2Landmark(1:Num_landmark,:);
        H_Landmark2antenas = fading_antenas + 0.1 * rand(Num_landmark,Num_antenas);
        %% Channel Data Acquisition
        [data_Alice,data_Eve] = data_generate(Num_alldata,Num_landmark,Num_antenas,H_Alice2Landmark,H_Eve2Landmark,H_Landmark2antenas);
        
        %% System Data Selection
        idx_dataSample = round(rand(Num_trData+Num_timeSlot,1));
        
        %% 
        data_table_cost = zeros(Num_landmark,Num_landmark*Num_antenas);
        
        %% dfw data
        record_error_dfw = zeros(Num_trData+Num_timeSlot,2);         % actual/estimated result
        record_comCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % communication overhead
        record_cpCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % computation overhead
     
        %% iag data
        record_error_iag= zeros(Num_trData+Num_timeSlot,2);         % actual/estimated result
        record_comCost_iag = zeros(Num_trData+Num_timeSlot+1,1);      % communication overhead
        record_cpCost_iag = zeros(Num_trData+Num_timeSlot+1,1);       % computation overhead
               
        %% fw data
        record_error_fw= zeros(Num_trData+Num_timeSlot,2);         % actual/estimated result
        record_comCost_fw = zeros(Num_trData+Num_timeSlot+1,1);      % communication overhead
        record_cpCost_fw = zeros(Num_trData+Num_timeSlot+1,1);       % computation overhead

        
        %% dfw
        
        idx_Alice = 1;            % index of legal
        idx_Eve = 1;              % index of illegal
        
        data_dfw = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas,Num_landmark);
        data_Y_dfw = zeros(Num_trData+Num_timeSlot,1);
        
        for i = 1:Num_trData
            if(idx_dataSample(i,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_dfw(i,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
        end
        data_Y_dfw = idx_dataSample(1:Num_trData,1);
        
        for j = 1:Num_landmark
            data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) = Num_trData;
        end
        
        %% obtain beta
        model_data_dfw = zeros(Num_trData,Num_landmark*Num_antenas,Num_landmark);
        for j = 1:Num_landmark
            model_data_dfw(:,:,j) = data_dfw(1:Num_trData,:,j);
        end
        
        [model_beta_dfw,mu_dfw,d_dfw,num_transmit_dfw,cp_beta_dfw,data_table_cost...
            ] = get_model_dfw_2(model_data_dfw,data_Y_dfw(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,...
            data_table_cost,...
            num_iter);
        
        record_comCost_dfw(Num_trData+1,1) = record_comCost_dfw(Num_trData+1,1) + num_transmit_dfw;
        record_cpCost_dfw(Num_trData+1,1) = record_cpCost_dfw(Num_trData+1,1) + cp_beta_dfw;
        
        %% update model
        Num_count_dfw = 0; 
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
            
            Num_count_dfw =  Num_count_dfw + 1;
            
            
            if(idx_dataSample(t,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_dfw(t,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
            
            test_dfw = zeros(Num_landmark,Num_antenas);
            y_dfw = zeros(Num_landmark,1);
            for j = 1:Num_landmark
                test_dfw(j,:) = ( data_dfw(t,Num_antenas*(j-1)+1:Num_antenas*j,j) - mu_dfw(1,Num_antenas*(j-1)+1:Num_antenas*j) )./ d_dfw(1,Num_antenas*(j-1)+1:Num_antenas*j);
                y_dfw(j,1) = test_dfw(j,:) * model_beta_dfw(Num_antenas*(j-1)+1:Num_antenas*j);
                
            end
            
            record_cpCost_dfw(t,1) = record_cpCost_dfw(t,1) + 2 * Num_antenas - 1;      % beta_m * H_m^i
            
            record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark;      % 此处传输量为Num_landmark
            
            
            y_sum_dfw = 0;
            for j = 1:Num_landmark
                y_sum_dfw = y_sum_dfw + y_dfw(j,1);
            end
            
            record_cpCost_dfw(t,1) = record_cpCost_dfw(t,1) + Num_landmark - 1;      % beta_0 + all(beta_m * H_m^i)
            
            Pr_fit = 1/(1+exp(y_sum_dfw));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
           
            data_Y_dfw(t,1) = idx_dataSample(t,1);  
            
            if Num_renew > Num_trData
                if Num_count_dfw > ( Num_renew - Num_trData )
                    record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark; 
                end
            else
                record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark;   
            end
          
            record_error_dfw(t,:) = [idx_dataSample(t,1),is_legel];
            
            %% new model
            for j = 1:Num_landmark
                model_data_dfw(:,:,j) = up_shift_1(model_data_dfw(:,:,j));
                model_data_dfw(end,:,j) = data_dfw(t,:,j);
            end
            
            
            for index = 1:Num_landmark*Num_antenas
                for j = 1:Num_landmark
                    if ( data_table_cost(j,index) ~= 0 )
                        data_table_cost(j,index) = data_table_cost(j,index) - 1;
                    end
                end
                
            end
           
            for j = 1:Num_landmark
                data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) = data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) + 1;
            end
            
            
            if Num_count_dfw == Num_renew
                [model_beta_dfw,mu_dfw,d_dfw,num_transmit_dfw,cp_beta_dfw,data_table_cost...
                    ] = get_model_dfw_2(model_data_dfw,data_Y_dfw(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,...
                    data_table_cost,...
                    num_iter);
               
                record_comCost_dfw(t+1,1) = record_comCost_dfw(t+1,1) + num_transmit_dfw;
                
                record_cpCost_dfw(t+1,1) = record_cpCost_dfw(t+1,1) + cp_beta_dfw;
                
                Num_count_dfw = 0;
            end
            
        end
        
       
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_dfw(1,count) = data_record_comCost_dfw(1,count)+sum(record_comCost_dfw(t,1));% communication overhead
        data_record_cpCost_dfw(1,count) = data_record_cpCost_dfw(1,count)+sum(record_cpCost_dfw(t,1));%computation overhead
        data_record_error_false_dfw(1,count) = data_record_error_false_dfw(1,count)+size(find((record_error_dfw(t,1)-record_error_dfw(t,2))==1),1)/Num_timeSlot; %pf
        data_record_error_miss_dfw(1,count) = data_record_error_miss_dfw(1,count)+size(find((record_error_dfw(t,1)-record_error_dfw(t,2))==-1),1)/Num_timeSlot; %pm
       
        
        %% iag
        
        
        data_iag = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas,Num_landmark);
        data_Bob_iag = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas);
        
        data_Y_iag = zeros(Num_trData+Num_timeSlot,1);
        
        for i = 1:Num_trData
            if(idx_dataSample(i,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_iag(i,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
        end
        data_Y_iag = idx_dataSample(1:Num_trData,1);
        
        
        for j = 1:Num_landmark
            data_Bob_iag(:,Num_antenas*(j-1)+1:Num_antenas*j) = data_iag(:,Num_antenas*(j-1)+1:Num_antenas*j,j);
        end
        
       
        [model_beta_iag,mu_iag,d_iag,cp_beta_iag] = ...
            get_model_IAG_2(data_Bob_iag(1:Num_trData,:),data_Y_iag(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,num_iter);
        
        
        record_comCost_iag(Num_trData+1,1) = record_comCost_iag(Num_trData+1,1) + Num_landmark*Num_antenas*Num_trData;
        
        record_cpCost_iag(Num_trData+1,1) = record_cpCost_iag(Num_trData+1,1) + cp_beta_iag;
        
        
        Num_count_iag = 0; 
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
            
            Num_count_iag =  Num_count_iag + 1;
            
            
            if(idx_dataSample(t,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_iag(t,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
            
            for j = 1:Num_landmark
                data_Bob_iag(t,Num_antenas*(j-1)+1:Num_antenas*j) = data_iag(t,Num_antenas*(j-1)+1:Num_antenas*j,j);
            end
            
            
            record_comCost_iag(t,1) = record_comCost_iag(t,1) + Num_landmark * Num_antenas;      % 此处传输量为一个数据包的长度，Num_landmark * Num_antenas
            
            
            X_test = (data_Bob_iag(t,:) - mu_iag) ./ d_iag;
            y_fit = X_test * model_beta_iag;
            Pr_fit = 1/(1+exp(y_fit));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
            
            record_cpCost_iag(t,1) = record_cpCost_iag(t,1) + 2 * Num_landmark * Num_antenas;      % beta_0 + beta * H_i
            
            data_Y_iag(t,1) = idx_dataSample(t,1);
            
            record_error_iag(t,:) = [idx_dataSample(t,1),is_legel];
            
            
            if Num_count_iag == Num_renew
                
                [model_beta_iag,mu_iag,d_iag,cp_beta_iag] = ...
                    get_model_IAG_2(data_Bob_iag(t-Num_trData+1:t,:),data_Y_iag(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,num_iter);
                
                record_cpCost_iag(t+1,1) = record_cpCost_iag(t+1,1) + cp_beta_iag;
                
                Num_count_iag = 0;
            end
            
        end
        
       
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_iag(1,count) = data_record_comCost_iag(1,count)+sum(record_comCost_iag(t,1));
        data_record_cpCost_iag(1,count) = data_record_cpCost_iag(1,count)+sum(record_cpCost_iag(t,1));
        data_record_error_false_iag(1,count) = data_record_error_false_iag(1,count)+size(find((record_error_iag(t,1)-record_error_iag(t,2))==1),1)/Num_timeSlot; 
        data_record_error_miss_iag(1,count) = data_record_error_miss_iag(1,count)+size(find((record_error_iag(t,1)-record_error_iag(t,2))==-1),1)/Num_timeSlot; 
       
        
        %% fw
        
        
        data_fw = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas,Num_landmark);
        data_Bob_fw = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas);
        
        data_Y_fw = zeros(Num_trData+Num_timeSlot,1);
        
        for i = 1:Num_trData
            if(idx_dataSample(i,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_fw(i,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
        end
        data_Y_fw = idx_dataSample(1:Num_trData,1);
        
        
        for j = 1:Num_landmark
            data_Bob_fw(:,Num_antenas*(j-1)+1:Num_antenas*j) = data_fw(:,Num_antenas*(j-1)+1:Num_antenas*j,j);
        end
        
       
        [model_beta_fw,mu_fw,d_fw,cp_beta_fw] = ...
            get_model_fw(data_Bob_fw(1:Num_trData,:),data_Y_fw(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,num_iter);
        
        
        record_comCost_fw(Num_trData+1,1) = record_comCost_fw(Num_trData+1,1) + Num_landmark*Num_antenas*Num_trData;
       
        record_cpCost_fw(Num_trData+1,1) = record_cpCost_fw(Num_trData+1,1) + cp_beta_fw;
        
        
        Num_count_fw = 0; 
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
          
            Num_count_fw =  Num_count_fw + 1;
            
           
            if(idx_dataSample(t,1) == 1)
                RSSI = data_Alice(idx_Alice,:);
                idx_Alice = idx_Alice + 1;
            else
                RSSI = data_Eve(idx_Eve,:);
                idx_Eve = idx_Eve + 1;
            end
            for j = 1:Num_landmark
                data_fw(t,Num_antenas*(j-1)+1:Num_antenas*j,j) = RSSI(1,Num_antenas*(j-1)+1:Num_antenas*j);
            end
            
            
            for j = 1:Num_landmark
                data_Bob_fw(t,Num_antenas*(j-1)+1:Num_antenas*j) = data_fw(t,Num_antenas*(j-1)+1:Num_antenas*j,j);
            end
            
           
            record_comCost_fw(t,1) = record_comCost_fw(t,1) + Num_landmark * Num_antenas;      % 此处传输量为一个数据包的长度，Num_landmark * Num_antenas
            
            
            X_test = (data_Bob_fw(t,:) - mu_fw) ./ d_fw;
            y_fit = X_test * model_beta_fw;
            Pr_fit = 1/(1+exp(y_fit));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
            
            record_cpCost_fw(t,1) = record_cpCost_fw(t,1) + 2 * Num_landmark * Num_antenas;      % beta_0 + beta * H_i
            
            
            data_Y_fw(t,1) = idx_dataSample(t,1);
           
            record_error_fw(t,:) = [idx_dataSample(t,1),is_legel];
            
            
            if Num_count_fw == Num_renew
                
                [model_beta_fw,mu_fw,d_fw,cp_beta_fw] = ...
                    get_model_fw(data_Bob_fw(t-Num_trData+1:t,:),data_Y_fw(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,num_iter);
                
                record_cpCost_fw(t+1,1) = record_cpCost_fw(t+1,1) + cp_beta_fw;
                
                Num_count_fw = 0;
            end
            
        end
        
       
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_fw(1,count) = data_record_comCost_fw(1,count)+sum(record_comCost_fw(t,1));
        data_record_cpCost_fw(1,count) = data_record_cpCost_fw(1,count)+sum(record_cpCost_fw(t,1));
        data_record_error_false_fw(1,count) = data_record_error_false_fw(1,count)+size(find((record_error_fw(t,1)-record_error_fw(t,2))==1),1)/Num_timeSlot; 
        data_record_error_miss_fw(1,count) = data_record_error_miss_fw(1,count)+size(find((record_error_fw(t,1)-record_error_fw(t,2))==-1),1)/Num_timeSlot; 
        
        
    end
    
    %% end
    datestr(now)
    
end

for count = 1:size(num_landmark)
    data_record_comCost_dfw(1,count) = data_record_comCost_dfw(1,count)/Num_cycle;
    data_record_cpCost_dfw(1,count) = data_record_cpCost_dfw(1,count)/Num_cycle;
    data_record_error_false_dfw(1,count) =  data_record_error_false_dfw(1,count)/Num_cycle;
    data_record_error_miss_dfw(1,count) = data_record_error_miss_dfw(1,count)/Num_cycle;
    % mse_dfw(1,count) =  mse_dfw(1,count)/Num_cycle;
    data_record_comCost_iag(1,count) = data_record_comCost_iag(1,count)/Num_cycle;
    data_record_cpCost_iag(1,count) = data_record_cpCost_iag(1,count)/Num_cycle;
    data_record_error_false_iag(1,count) =  data_record_error_false_iag(1,count)/Num_cycle;
    data_record_error_miss_iag(1,count) = data_record_error_miss_iag(1,count)/Num_cycle;
    % mse_iag(1,count) =  mse_iag(1,count)/Num_cycle;
    data_record_comCost_fw(1,count) = data_record_comCost_fw(1,count)/Num_cycle;
    data_record_cpCost_fw(1,count) = data_record_cpCost_fw(1,count)/Num_cycle;
    data_record_error_false_fw(1,count) =  data_record_error_false_fw(1,count)/Num_cycle;
    data_record_error_miss_fw(1,count) = data_record_error_miss_fw(1,count)/Num_cycle;
    % mse_fw(1,count) =  mse_fw(1,count)/Num_cycle;
end

figure
plot(num_landmark,data_record_error_false_dfw,'r-d');hold on
plot(num_landmark,data_record_error_miss_dfw,'r->');hold on
plot(num_landmark,data_record_error_false_iag,'b-<');hold on
plot(num_landmark,data_record_error_miss_iag,'b-o');hold on
plot(num_landmark,data_record_error_false_fw,'k-.d');hold on
plot(num_landmark,data_record_error_miss_fw,'k-.>');hold on
legend('DFW,Pf','DFW,Pm','IAG,Pf','IAG,Pm','FW,Pf','FW,Pm')
xlabel('Number of landmark')
ylabel('Average error rate')

figure
plot(num_landmark,data_record_comCost_dfw,'r-d');hold on
plot(num_landmark,data_record_comCost_iag,'b->');hold on
plot(num_landmark,data_record_comCost_fw,'k-o');hold on
legend('DFW','IAG','FW')
xlabel('Number of landmark')
ylabel('Communication cost')

figure
plot(num_landmark,data_record_cpCost_dfw,'r-d');hold on
plot(num_landmark,data_record_cpCost_iag,'b->');hold on
plot(num_landmark,data_record_cpCost_fw,'k-o');hold on
legend('DFW','IAG','FW')
xlabel('Number of landmark')
ylabel('Computation cost')


%% data_landmark num_antenna num_index
save landmark_false_dfw_1207_6_8_1.mat data_record_error_false_dfw
save landmark_miss_dfw_1207_6_8_1.mat data_record_error_miss_dfw
save landmark_false_iag_1207_6_8_1.mat data_record_error_false_iag
save landmark_miss_iag_1207_6_8_1.mat data_record_error_miss_iag
save landmark_false_fw_1207_6_8_1.mat data_record_error_false_fw
save landmark_miss_fw_1207_6_8_1.mat data_record_error_miss_fw
save landmark_comcost_dfw_1207_6_8_1.mat data_record_comCost_dfw
save landmark_comcost_iag_1207_6_8_1.mat data_record_comCost_iag
save landmark_comcost_fw_1207_6_8_1.mat data_record_comCost_fw
save landmark_cpcost_dfw_1207_6_8_1.mat data_record_cpCost_dfw
save landmark_cpcost_iag_1207_6_8_1.mat data_record_cpCost_iag
save landmark_cpcost_fw_1207_6_8_1.mat data_record_cpCost_fw


