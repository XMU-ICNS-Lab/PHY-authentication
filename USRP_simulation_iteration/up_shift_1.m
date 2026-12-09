function Y = up_shift_1(X)
[m n] = size(X);
Y=zeros(m,n);
Y(1:end-1,:) = X(2:end,:);
Y(end,:) = 0;