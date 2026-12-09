function [model_beta,mu,d,comCost,cpCost,data_table_cost]= get_model_dfw(data,...
    data_Y,...
    Num_landmark,...
    Num_antenas,...
    Num_trData,...
    data_table_cost,...
    iter_num)

mu_landmark = zeros(1,Num_landmark*Num_antenas);
d_landmark = zeros(1,Num_landmark*Num_antenas);
mu = zeros(1,Num_landmark*Num_antenas);
d = zeros(1,Num_landmark*Num_antenas);
for q = 1:Num_landmark
    [data(:,:,q),mu_landmark,d_landmark] = normalize_2014(data(:,:,q));    %  normalize
    mu(1,Num_antenas*(q-1)+1:Num_antenas*q) = mu_landmark(1,Num_antenas*(q-1)+1:Num_antenas*q);
    d(1,Num_antenas*(q-1)+1:Num_antenas*q) = d_landmark(1,Num_antenas*(q-1)+1:Num_antenas*q);
end
data_Y = center_2014(data_Y);                      % centralize


%% Initialization
num_transmit = 0;          
num_cp = 0;                
Num_iter = iter_num;       
model_beta_limit = 10;     
model_beta = zeros(Num_landmark*Num_antenas,1); 
for i = 1:Num_iter
    
    j_broadcase = 1;
    S = zeros(Num_landmark,1); % S_m
    
    IndexGrad = zeros(Num_landmark,1); 
    Grad_broadcast = zeros(Num_landmark,1); 
    grad = zeros(Num_landmark*Num_antenas,Num_landmark);
    for q = 1:Num_landmark
        
        for j = 1:Num_trData
            grad(Num_antenas*(q-1)+1:Num_antenas*q,q) = grad(Num_antenas*(q-1)+1:Num_antenas*q,q) + ...
                data(j,Num_antenas*(q-1)+1:Num_antenas*q,q)'*(exp(data(j,:,q) * model_beta)/ ...
                (log(exp(1)) * (1 + exp(data(j,:,q) * model_beta))) - ...
                data_Y(j));
            
            num_cp = num_cp + (2 * Num_landmark * Num_antenas + 4 + Num_antenas);
        end
        
        
        num_cp = num_cp + (Num_trData - 1) * Num_antenas;
        
        
        for k = Num_antenas*(q-1)+1:Num_antenas*q
            S(q,1) = S(q,1) + model_beta(k,1) * grad(k,q);  %% ??S_L1 =  model_beta(Num_antenas*0+1:Num_antenas*1,1) * grad_L1(Num_antenas*0+1:Num_antenas*1);
        end
        [maxGrad(q,1),IndexGrad(q,1)] = max(abs(grad(:,q)));
        Grad_broadcast(q,1) = grad(IndexGrad(q,1),q);
        
        
        num_cp = num_cp + Num_antenas -1;
        
    end
    
    
    
    grad_dfw = zeros(Num_antenas*Num_landmark,1);
    for q = 1:Num_landmark
        grad_dfw(Num_antenas*(q-1)+1:Num_antenas*q,1) = grad(Num_antenas*(q-1)+1:Num_antenas*q,q);
    end
    
  
    S_broadcast = S;
    grad_receive = Grad_broadcast;
    
    num_transmit = num_transmit + 3*Num_landmark; 
    
    
    [maxGrad_Rec,idxGrad_Rec] = max(abs(grad_receive));
   
    num_transmit = num_transmit +1*Num_landmark;
    for q = 1:Num_landmark
        if idxGrad_Rec == q
            j_broadcase = IndexGrad(q,1);
            for m = 1:Num_landmark
                if m~=q
                    if (data_table_cost(m,j_broadcase)~=Num_trData)
                        data(:,j_broadcase,m) = data(:,j_broadcase,q);
                        
                    end
                end
            end
           
            num_transmit = num_transmit + (Num_landmark-1) * Num_trData;
            for m = 1:Num_landmark
                if m~=q
                    num_transmit = num_transmit - data_table_cost(m,j_broadcase);
                    data_table_cost(m,j_broadcase) = Num_trData;
                end
            end
        end
    end
    
    %% update ĞÂbeta
    e_k = zeros(Num_landmark*Num_antenas,1);
    e_k(j_broadcase) = 1;
    s_k = sign(-Grad_broadcast(idxGrad_Rec))*model_beta_limit*e_k;
    
    num_cp = num_cp + (Num_landmark * Num_antenas + 3) * Num_landmark;
  
    gamma = 2/(i+2);
    
    num_cp = num_cp + 2 * Num_landmark;
    
    model_beta = (1-gamma)*model_beta+gamma*s_k;
    
    num_cp = num_cp + (3 * Num_landmark * Num_antenas + 1) * Num_landmark;
    
    
    num_cp = num_cp + 1 * Num_landmark;
    
end
model_beta;
mu;
d;
comCost = num_transmit;
cpCost = num_cp;