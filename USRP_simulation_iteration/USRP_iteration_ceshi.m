clear all;
clc;

%% 选取Alice和Eve的数据
load ('T1_a2.mat');
data_Alice = eval('data_1');
load ('T2_a2.mat');
data_Eve = eval('data_1');


%% 系统假设Alice、Eve、5个Landmark、Bob
Num_landmark = 5; %设置监督节点数目为横坐标,向量名首字母小写
Num_antenas = 2;

%% 初始信道数据采集，应放在循环内部
Num_alldata = 2000;
%[data_Alice,data_Eve] = data_generate(Num_alldata,Num_landmark,Num_antenas,H_Alice2Landmark,H_Eve2Landmark,H_Landmark2antenas);

%% 系统相关参数
% 11.28
% Num_trData = 300;         %模型训练集长度
% Num_timeSlot = 100;       %仿真时隙长度
% 11.29
Num_trData = 100;         %模型训练集长度
Num_timeSlot = 400;       %仿真时隙长度
Num_cycle = 1000;            %设置循环次数

%% 模型更新周期
Num_renew = 200;

%% 更改迭代次数
% num_iter=[1;2;3;5;10;20;30;50;100;150;200];
num_iter = (1:15)';

%% 数据初始化
data_record_comCost_iag = zeros(1,size(num_iter,1));
data_record_cpCost_iag = zeros(1,size(num_iter,1));
data_record_error_false_iag = zeros(1,size(num_iter,1));
data_record_error_miss_iag = zeros(1,size(num_iter,1));

data_record_comCost_dfw = zeros(1,size(num_iter,1));
data_record_cpCost_dfw = zeros(1,size(num_iter,1));
data_record_error_false_dfw = zeros(1,size(num_iter,1));
data_record_error_miss_dfw = zeros(1,size(num_iter,1));

data_record_comCost_fw = zeros(1,size(num_iter,1));
data_record_cpCost_fw = zeros(1,size(num_iter,1));
data_record_error_false_fw = zeros(1,size(num_iter,1));
data_record_error_miss_fw = zeros(1,size(num_iter,1));

%% 初始化Alice\Eve的数据起始位置
Alice_lib = 5000:10000; % Alice的数据标签
Alice_lib_pro = 1/size(Alice_lib,2) * ones(1,size(Alice_lib,2));
Eve_lib = 5000:10000; % Eve的数据标签
Eve_lib_pro = 1/size(Eve_lib,2) * ones(1,size(Eve_lib,2));

for n=1:Num_cycle
    
    %% 显示循环开始的时间
    datestr(now)
    
    %% 指定Alice和Eve数据开始的位置
    Alice_index = randsrc(1,1,[Alice_lib;Alice_lib_pro]);
    Eve_index = randsrc(1,1,[Eve_lib;Eve_lib_pro]);
    
    for count = 1:size(num_iter)
        
        Num_iter = num_iter(count);
        
        %% 初始信道数据采集
        % [data_Alice,data_Eve] = data_generate(Num_alldata,Num_landmark,Num_antenas,H_Alice2Landmark,H_Eve2Landmark,H_Landmark2antenas);
        
        %% 系统数据选取
        idx_dataSample = round(rand(Num_trData+Num_timeSlot,1));
        
        %% 上帝视角
        % data_table = zeros(Num_landmark,Num_landmark*Num_antenas);
        data_table_cost = zeros(Num_landmark,Num_landmark*Num_antenas);%用于计算通信量
        
        % data_table_Bob = zeros(1,Num_landmark*Num_antenas);
        
        %% dfw数据记录参数相关
        record_error_dfw = zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        record_comCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % 计算通信量
        record_cpCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % mse_dfw = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        %% iag数据记录参数相关
        record_error_iag= zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        record_comCost_iag = zeros(Num_trData+Num_timeSlot+1,1);      % 计算通信量
        record_cpCost_iag = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % mse_iag = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        %% fw数据记录参数相关
        record_error_fw= zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        record_comCost_fw = zeros(Num_trData+Num_timeSlot+1,1);      % 计算通信量
        record_cpCost_fw = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % mse_iag = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        
        %% iag的仿真
        % disp('iag start');
        
        idx_Alice = Alice_index;            %合法数据当前索引
        idx_Eve = Eve_index;              %非法数据当前索引
        
        %% 训练数据记录
        data_iag = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas,Num_landmark);
        data_Bob_iag = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas);
        %% 判断结果记录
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
        
        %% landmark将数据传给Bob
        for j = 1:Num_landmark
            data_Bob_iag(:,Num_antenas*(j-1)+1:Num_antenas*j) = data_iag(:,Num_antenas*(j-1)+1:Num_antenas*j,j);
        end
        
        %% iag根据初始训练数据获得训练模型
        [model_beta_iag,mu_iag,d_iag,cp_beta_iag] = ...
            get_model_IAG_3(data_Bob_iag(1:Num_trData,:),data_Y_iag(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,Num_iter);
        
        %% 计算传输数据量,算上第一次建立模型的通信量
        record_comCost_iag(Num_trData+1,1) = record_comCost_iag(Num_trData+1,1) + Num_landmark*Num_antenas*Num_trData;
        %% 统计首次建立模型的计算量
        record_cpCost_iag(Num_trData+1,1) = record_cpCost_iag(Num_trData+1,1) + cp_beta_iag;
        
        %% 模型更新时隙
        Num_count_iag = 0; % 初始化模型更新条件
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
            % 统计接收包的数目
            Num_count_iag =  Num_count_iag + 1;
            
            %landmark收包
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
            
            % Landmark将包裹发送给Bob
            for j = 1:Num_landmark
                data_Bob_iag(t,Num_antenas*(j-1)+1:Num_antenas*j) = data_iag(t,Num_antenas*(j-1)+1:Num_antenas*j,j);
            end
            
            % 计算数据量
            record_comCost_iag(t,1) = record_comCost_iag(t,1) + Num_landmark * Num_antenas;      % 此处传输量为一个数据包的长度，Num_landmark * Num_antenas
            
            % Bob收包并判决
            X_test = (data_Bob_iag(t,:) - mu_iag) ./ d_iag;
            y_fit = X_test * model_beta_iag;
            Pr_fit = 1/(1+exp(y_fit));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
            % 统计计算量
            record_cpCost_iag(t,1) = record_cpCost_iag(t,1) + 2 * Num_landmark * Num_antenas;      % beta_0 + beta * H_i
            % 记录判决结果
            %data_Y(t,1) = is_legel;
            data_Y_iag(t,1) = idx_dataSample(t,1);
            % 记录判决和真实结果
            record_error_iag(t,:) = [idx_dataSample(t,1),is_legel];
            
            %% 判断是否满足更新模型条件
            if Num_count_iag == Num_renew
                % 满足更新模型条件，更新模型
                [model_beta_iag,mu_iag,d_iag,cp_beta_iag] = ...
                    get_model_IAG_3(data_Bob_iag(t-Num_trData+1:t,:),data_Y_iag(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,Num_iter);
                % 统计计算量
                record_cpCost_iag(t+1,1) = record_cpCost_iag(t+1,1) + cp_beta_iag;
                % 更新模型判别条件归0
                Num_count_iag = 0;
            end
            
        end
        
        %%统计iag第num_iter次仿真的通信量、虚警、误报
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_iag(1,count) = data_record_comCost_iag(1,count)+sum(record_comCost_iag(t,1));%total通信量
        % data_record_comCost_iag(1,count) = data_record_comCost_iag(1,count)+sum(record_comCost_dfw(t,1))/Num_timeSlot;%平均通信量
        data_record_cpCost_iag(1,count) = data_record_cpCost_iag(1,count)+sum(record_cpCost_iag(t,1));%total计算量
        data_record_error_false_iag(1,count) = data_record_error_false_iag(1,count)+size(find((record_error_iag(t,1)-record_error_iag(t,2))==1),1)/Num_timeSlot; %误警率
        data_record_error_miss_iag(1,count) = data_record_error_miss_iag(1,count)+size(find((record_error_iag(t,1)-record_error_iag(t,2))==-1),1)/Num_timeSlot; %漏报率
        % mse_dfw(1,count) = mse_dfw(1,count)+sum((record_error_dfw(t,1)-record_error_dfw(t,2)).^2)/Num_timeSlot; %MSE
        
        %% fw的仿真
        % disp('iag start');
        
        idx_Alice = Alice_index;            %合法数据当前索引
        idx_Eve = Eve_index;              %非法数据当前索引
        
        %% 训练数据记录
        data_fw = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas,Num_landmark);
        data_Bob_fw = zeros(Num_trData+Num_timeSlot,Num_landmark*Num_antenas);
        %% 判断结果记录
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
        
        %% landmark将数据传给Bob
        for j = 1:Num_landmark
            data_Bob_fw(:,Num_antenas*(j-1)+1:Num_antenas*j) = data_fw(:,Num_antenas*(j-1)+1:Num_antenas*j,j);
        end
        
        %% fw根据初始训练数据获得训练模型
        [model_beta_fw,mu_fw,d_fw,cp_beta_fw] = ...
            get_model_fw(data_Bob_fw(1:Num_trData,:),data_Y_fw(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,Num_iter);
        
        %% 计算传输数据量,算上第一次建立模型的通信量
        record_comCost_fw(Num_trData+1,1) = record_comCost_fw(Num_trData+1,1) + Num_landmark*Num_antenas*Num_trData;
        %% 统计首次建立模型的计算量
        record_cpCost_fw(Num_trData+1,1) = record_cpCost_fw(Num_trData+1,1) + cp_beta_fw;
        
        %% 模型更新时隙
        Num_count_fw = 0; % 初始化模型更新条件
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
            % 统计接收包的数目
            Num_count_fw =  Num_count_fw + 1;
            
            %landmark收包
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
            
            % Landmark将包裹发送给Bob
            for j = 1:Num_landmark
                data_Bob_fw(t,Num_antenas*(j-1)+1:Num_antenas*j) = data_fw(t,Num_antenas*(j-1)+1:Num_antenas*j,j);
            end
            
            % 计算数据量
            record_comCost_fw(t,1) = record_comCost_fw(t,1) + Num_landmark * Num_antenas;      % 此处传输量为一个数据包的长度，Num_landmark * Num_antenas
            
            % Bob收包并判决
            X_test = (data_Bob_fw(t,:) - mu_fw) ./ d_fw;
            y_fit = X_test * model_beta_fw;
            Pr_fit = 1/(1+exp(y_fit));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
            % 统计计算量
            record_cpCost_fw(t,1) = record_cpCost_fw(t,1) + 2 * Num_landmark * Num_antenas;      % beta_0 + beta * H_i
            % 记录判决结果
            %data_Y(t,1) = is_legel;
            data_Y_fw(t,1) = idx_dataSample(t,1);
            % 记录判决和真实结果
            record_error_fw(t,:) = [idx_dataSample(t,1),is_legel];
            
            %% 判断是否满足更新模型条件
            if Num_count_fw == Num_renew
                % 满足更新模型条件，更新模型
                [model_beta_fw,mu_fw,d_fw,cp_beta_fw] = ...
                    get_model_fw(data_Bob_fw(t-Num_trData+1:t,:),data_Y_fw(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,Num_iter);
                % 统计计算量
                record_cpCost_fw(t+1,1) = record_cpCost_fw(t+1,1) + cp_beta_fw;
                % 更新模型判别条件归0
                Num_count_fw = 0;
            end
            
        end
        
        %%统计fw第num_iter次仿真的通信量、虚警、误报
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_fw(1,count) = data_record_comCost_fw(1,count)+sum(record_comCost_fw(t,1));%total通信量
        % data_record_comCost_fw(1,count) = data_record_comCost_fw(1,count)+sum(record_comCost_fw(t,1))/Num_timeSlot;%平均通信量
        data_record_cpCost_fw(1,count) = data_record_cpCost_fw(1,count)+sum(record_cpCost_fw(t,1));%total计算量
        data_record_error_false_fw(1,count) = data_record_error_false_fw(1,count)+size(find((record_error_fw(t,1)-record_error_fw(t,2))==1),1)/Num_timeSlot; %误警率
        data_record_error_miss_fw(1,count) = data_record_error_miss_fw(1,count)+size(find((record_error_fw(t,1)-record_error_fw(t,2))==-1),1)/Num_timeSlot; %漏报率
        % mse_fw(1,count) = mse_fw(1,count)+sum((record_error_fw(t,1)-record_error_fw(t,2)).^2)/Num_timeSlot; %MSE
        
        %% dfw仿真
        % disp('dfw start');
        
        idx_Alice = Alice_index;            %合法数据当前索引
        idx_Eve = Eve_index;              %非法数据当前索引
        
        %% 训练数据记录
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
        
        %% 上帝视角
        for j = 1:Num_landmark
            data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) = Num_trData;
        end
        
        %% dfw根据初始训练数据获得训练模型
        model_data_dfw = zeros(Num_trData,Num_landmark*Num_antenas,Num_landmark);
        for j = 1:Num_landmark
            model_data_dfw(:,:,j) = data_dfw(1:Num_trData,:,j);
        end
        
        [model_beta_dfw,mu_dfw,d_dfw,num_transmit_dfw,cp_beta_dfw,data_table_cost...
            ] = get_model_dfw_2(model_data_dfw,data_Y_dfw(1:Num_trData,:),...
            Num_landmark,Num_antenas,Num_trData,...
            data_table_cost,...
            Num_iter);
        
        %% 计算传输数据量,算上第一次建立模型的通信量
        record_comCost_dfw(Num_trData+1,1) = record_comCost_dfw(Num_trData+1,1) + +num_transmit_dfw;
        %% 统计计算量，算上第一次建立模型的通信量
        record_cpCost_dfw(Num_trData+1,1) = record_cpCost_dfw(Num_trData+1,1) + cp_beta_dfw;
        
        %% 模型更新时隙
        Num_count_dfw = 0; % 初始化模型更新条件
        for t = Num_trData+1:Num_trData+Num_timeSlot
            
            % 统计接收包的数目
            Num_count_dfw =  Num_count_dfw + 1;
            
            % Landmark收包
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
            
            % Landmark计算判决并发送给Bob
            test_dfw = zeros(Num_landmark,Num_antenas);
            y_dfw = zeros(Num_landmark,1);
            for j = 1:Num_landmark
                test_dfw(j,:) = ( data_dfw(t,Num_antenas*(j-1)+1:Num_antenas*j,j) - mu_dfw(1,Num_antenas*(j-1)+1:Num_antenas*j) )./ d_dfw(1,Num_antenas*(j-1)+1:Num_antenas*j);
                y_dfw(j,1) = test_dfw(j,:) * model_beta_dfw(Num_antenas*(j-1)+1:Num_antenas*j);
                % 计算数据量，Landmark传输[ y_L1, y_L2, y_L3, y_L4, y_L5]
            end
            % 统计计算量
            record_cpCost_dfw(t,1) = record_cpCost_dfw(t,1) + 2 * Num_antenas - 1;      % beta_m * H_m^i
            % 计算通信量
            record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark;      % 此处传输量为Num_landmark
            
            % Bob收包并判决
            y_sum_dfw = 0;
            for j = 1:Num_landmark
                y_sum_dfw = y_sum_dfw + y_dfw(j,1);
            end
            % 统计计算量
            record_cpCost_dfw(t,1) = record_cpCost_dfw(t,1) + Num_landmark - 1;      % beta_0 + all(beta_m * H_m^i)
            
            Pr_fit = 1/(1+exp(y_sum_dfw));
            if Pr_fit < 0.5
                is_legel = 1;
            else
                is_legel = 0;
            end
            % 将判决结果广播给Landmark
            %data_Y(t,1) = is_legel;  %Bob将判决值广播给landmark
            data_Y_dfw(t,1) = idx_dataSample(t,1);  %Bob将真实值广播给landmark
            % 计算数据量，Bob广播真是结果给landmark
            if Num_renew > Num_trData
                if Num_count_dfw > ( Num_renew - Num_trData )
                    record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark; % 此处传输量为Num_landmark
                end
            else
                record_comCost_dfw(t,1) = record_comCost_dfw(t,1) + Num_landmark;   % 此处传输量为Num_landmark
            end
            % 记录判决和真实结果
            record_error_dfw(t,:) = [idx_dataSample(t,1),is_legel];
            
            %% 训练新模型
            for j = 1:Num_landmark
                model_data_dfw(:,:,j) = up_shift_1(model_data_dfw(:,:,j));
                model_data_dfw(end,:,j) = data_dfw(t,:,j);
            end
            
            % 上帝视角
            for index = 1:Num_landmark*Num_antenas
                for j = 1:Num_landmark
                    if ( data_table_cost(j,index) ~= 0 )
                        data_table_cost(j,index) = data_table_cost(j,index) - 1;
                    end
                end
                
            end
            % 将Landmark拥有数据的列指标变为Num_trData
            for j = 1:Num_landmark
                data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) = data_table_cost(j,Num_antenas*(j-1)+1:Num_antenas*j) + 1;
            end
            
            % 判断是否满足模型更新条件
            if Num_count_dfw == Num_renew
                [model_beta_dfw,mu_dfw,d_dfw,num_transmit_dfw,cp_beta_dfw,data_table_cost...
                    ] = get_model_dfw_2(model_data_dfw,data_Y_dfw(t-Num_trData+1:t,:),...
                    Num_landmark,Num_antenas,Num_trData,...
                    data_table_cost,...
                    Num_iter);
                % 计算数据量
                record_comCost_dfw(t+1,1) = record_comCost_dfw(t+1,1) + num_transmit_dfw;
                % 统计计算量
                record_cpCost_dfw(t+1,1) = record_cpCost_dfw(t+1,1) + cp_beta_dfw;
                % 更新模型判别条件归0
                Num_count_dfw = 0;
            end
            
        end
        
        %%统计dfw第num_iter次仿真的通信量、虚警、误报
        t = Num_trData+1:Num_trData+Num_timeSlot;
        data_record_comCost_dfw(1,count) = data_record_comCost_dfw(1,count)+sum(record_comCost_dfw(t,1));%total通信量
        %data_record_comCost_dfw(1,count) = data_record_comCost_dfw(1,count)+sum(record_comCost_dfw(t,1))/Num_timeSlot;%平均通信量
        data_record_cpCost_dfw(1,count) = data_record_cpCost_dfw(1,count)+sum(record_cpCost_dfw(t,1));%total计算量
        data_record_error_false_dfw(1,count) = data_record_error_false_dfw(1,count)+size(find((record_error_dfw(t,1)-record_error_dfw(t,2))==1),1)/Num_timeSlot; %误警率
        data_record_error_miss_dfw(1,count) = data_record_error_miss_dfw(1,count)+size(find((record_error_dfw(t,1)-record_error_dfw(t,2))==-1),1)/Num_timeSlot; %漏报率
        % mse_dfw(1,count) = mse_dfw(1,count)+sum((record_error_dfw(t,1)-record_error_dfw(t,2)).^2)/Num_timeSlot; %MSE
        
        
        
    end
    
    %% 显示循环结束的时间
    datestr(now)
    
end

for count = 1:size(num_iter)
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
plot(num_iter,data_record_error_false_dfw,'r-d');hold on
plot(num_iter,data_record_error_miss_dfw,'r->');hold on
plot(num_iter,data_record_error_false_iag,'b-<');hold on
plot(num_iter,data_record_error_miss_iag,'b-o');hold on
plot(num_iter,data_record_error_false_fw,'k-.d');hold on
plot(num_iter,data_record_error_miss_fw,'k-.>');hold on
legend('DFW,Pf','DFW,Pm','IAG,Pf','IAG,Pm','FW,Pf','FW,Pm')
xlabel('Number of Iteration')
ylabel('Average error rate')

figure
plot(num_iter,data_record_comCost_dfw,'r-d');hold on
plot(num_iter,data_record_comCost_iag,'b->');hold on
plot(num_iter,data_record_comCost_fw,'k-o');hold on
legend('DFW','IAG','FW')
xlabel('Number of  Iteration')
ylabel('Communication cost')

figure
plot(num_iter,data_record_cpCost_dfw,'r-d');hold on
plot(num_iter,data_record_cpCost_iag,'b->');hold on
plot(num_iter,data_record_cpCost_fw,'k-o');hold on
legend('DFW','IAG','FW')
xlabel('Number of  Iteration')
ylabel('Computation cost')


%% 日期_landmark数目_antenna数目_选取的发射机编号_编号
% save landmark_false_dfw_0623_5_2_45_3.mat data_record_error_false_dfw
% save landmark_miss_dfw_0623_5_2_45_3.mat data_record_error_miss_dfw
% save landmark_false_iag_0623_5_2_45_3.mat data_record_error_false_iag
% save landmark_miss_iag_0623_5_2_45_3.mat data_record_error_miss_iag
% save landmark_false_fw_0623_5_2_45_3.mat data_record_error_false_fw
% save landmark_miss_fw_0623_5_2_45_3.mat data_record_error_miss_fw
% save landmark_comcost_dfw_0623_5_2_45_3.mat data_record_comCost_dfw
% save landmark_comcost_iag_0623_5_2_45_3.mat data_record_comCost_iag
% save landmark_comcost_fw_0623_5_2_45_3.mat data_record_comCost_fw
% save landmark_cpcost_dfw_0623_5_2_45_3.mat data_record_cpCost_dfw
% save landmark_cpcost_iag_0623_5_2_45_3.mat data_record_cpCost_iag
% save landmark_cpcost_fw_0623_5_2_45_3.mat data_record_cpCost_fw

