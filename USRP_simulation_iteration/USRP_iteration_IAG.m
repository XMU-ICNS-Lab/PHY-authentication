clear all;
clc;

%% 选取Alice和Eve的数据
load ('T4_a2.mat');
data_Alice = eval('data_1');
load ('T5_a2.mat');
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
num_iter = (1:20)';

%% 数据初始化
data_record_comCost_iag = zeros(1,size(num_iter,1));
data_record_cpCost_iag = zeros(1,size(num_iter,1));
data_record_error_false_iag = zeros(1,size(num_iter,1));
data_record_error_miss_iag = zeros(1,size(num_iter,1));

% data_record_comCost_dfw = zeros(1,size(num_iter,1));
% data_record_cpCost_dfw = zeros(1,size(num_iter,1));
% data_record_error_false_dfw = zeros(1,size(num_iter,1));
% data_record_error_miss_dfw = zeros(1,size(num_iter,1));
%
% data_record_comCost_fw = zeros(1,size(num_iter,1));
% data_record_cpCost_fw = zeros(1,size(num_iter,1));
% data_record_error_false_fw = zeros(1,size(num_iter,1));
% data_record_error_miss_fw = zeros(1,size(num_iter,1));

%% 初始化Alice\Eve的数据起始位置
Alice_lib = 1:10000; % Alice的数据标签
Alice_lib_pro = 1/size(Alice_lib,2) * ones(1,size(Alice_lib,2));
Eve_lib = 1:10000; % Eve的数据标签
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
        % record_error_dfw = zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        % record_comCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % 计算通信量
        % record_cpCost_dfw = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % % mse_dfw = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        %% iag数据记录参数相关
        record_error_iag= zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        record_comCost_iag = zeros(Num_trData+Num_timeSlot+1,1);      % 计算通信量
        record_cpCost_iag = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % % mse_iag = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        
        %% fw数据记录参数相关
        % record_error_fw= zeros(Num_trData+Num_timeSlot,2);         % 记录真实结果和判决结果
        % record_comCost_fw = zeros(Num_trData+Num_timeSlot+1,1);      % 计算通信量
        % record_cpCost_fw = zeros(Num_trData+Num_timeSlot+1,1);       % 统计计算量
        % % mse_iag = zeros(Num_trData+Num_timeSlot,1);                  % MSE
        
        %% iag的仿真
        % disp('iag start');
        
        idx_Alice =  Alice_index;            %合法数据当前索引
        idx_Eve =  Eve_index;              %非法数据当前索引
        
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
        
        
        
    end
    
    %% 显示循环结束的时间
    datestr(now)
    
end

for count = 1:size(num_iter)
    % data_record_comCost_dfw(1,count) = data_record_comCost_dfw(1,count)/Num_cycle;
    % data_record_cpCost_dfw(1,count) = data_record_cpCost_dfw(1,count)/Num_cycle;
    % data_record_error_false_dfw(1,count) =  data_record_error_false_dfw(1,count)/Num_cycle;
    % data_record_error_miss_dfw(1,count) = data_record_error_miss_dfw(1,count)/Num_cycle;
    % % mse_dfw(1,count) =  mse_dfw(1,count)/Num_cycle;
    data_record_comCost_iag(1,count) = data_record_comCost_iag(1,count)/Num_cycle;
    data_record_cpCost_iag(1,count) = data_record_cpCost_iag(1,count)/Num_cycle;
    data_record_error_false_iag(1,count) =  data_record_error_false_iag(1,count)/Num_cycle;
    data_record_error_miss_iag(1,count) = data_record_error_miss_iag(1,count)/Num_cycle;
    % % mse_iag(1,count) =  mse_iag(1,count)/Num_cycle;
    % data_record_comCost_fw(1,count) = data_record_comCost_fw(1,count)/Num_cycle;
    % data_record_cpCost_fw(1,count) = data_record_cpCost_fw(1,count)/Num_cycle;
    % data_record_error_false_fw(1,count) =  data_record_error_false_fw(1,count)/Num_cycle;
    % data_record_error_miss_fw(1,count) = data_record_error_miss_fw(1,count)/Num_cycle;
    % % mse_fw(1,count) =  mse_fw(1,count)/Num_cycle;
end

figure
% plot(num_iter,data_record_error_false_dfw,'r-d');hold on
% plot(num_iter,data_record_error_miss_dfw,'r->');hold on
plot(num_iter,data_record_error_false_iag,'b-<');hold on
plot(num_iter,data_record_error_miss_iag,'b-o');hold on
% plot(num_iter,data_record_error_false_fw,'k-.d');hold on
% plot(num_iter,data_record_error_miss_fw,'k-.>');hold on
legend('IAG,Pf','IAG,Pm')
xlabel('Number of Iteration')
ylabel('Average error rate')

figure
% plot(num_iter,data_record_comCost_dfw,'r-d');hold on
plot(num_iter,data_record_comCost_iag,'b->');hold on
% plot(num_iter,data_record_comCost_fw,'k-o');hold on
legend('IAG')
xlabel('Number of  Iteration')
ylabel('Communication cost')

figure
% plot(num_iter,data_record_cpCost_dfw,'r-d');hold on
plot(num_iter,data_record_cpCost_iag,'b->');hold on
% plot(num_iter,data_record_cpCost_fw,'k-o');hold on
legend('IAG')
xlabel('Number of  Iteration')
ylabel('Computation cost')


%% 日期_landmark数目_antenna数目_编号
% save landmark_false_dfw_1219_6_4_1.mat data_record_error_false_dfw
% save landmark_miss_dfw_1219_6_4_1.mat data_record_error_miss_dfw
% save landmark_false_iag_1219_6_4_1.mat data_record_error_false_iag
% save landmark_miss_iag_1219_6_4_1.mat data_record_error_miss_iag
% save landmark_false_fw_1219_6_4_1.mat data_record_error_false_fw
% save landmark_miss_fw_1219_6_4_1.mat data_record_error_miss_fw
% save landmark_comcost_dfw_1219_6_4_1.mat data_record_comCost_dfw
% save landmark_comcost_iag_1219_6_4_1.mat data_record_comCost_iag
% save landmark_comcost_fw_1219_6_4_1.mat data_record_comCost_fw
% save landmark_cpcost_dfw_1219_6_4_1.mat data_record_cpCost_dfw
% save landmark_cpcost_iag_1219_6_4_1.mat data_record_cpCost_iag
% save landmark_cpcost_fw_1219_6_4_1.mat data_record_cpCost_fw

