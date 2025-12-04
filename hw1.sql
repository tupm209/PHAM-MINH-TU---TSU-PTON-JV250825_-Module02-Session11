CREATE DATABASE ss11;
USE ss11;

CREATE TABLE Accounts(
	accountId INT PRIMARY KEY auto_increment,
    balance DEC(10, 2)
);

CREATE TABLE Transactions(
	transactionId INT PRIMARY KEY auto_increment,
    fromAccountId INT NOT NULL,
    toAccountId INT NOT NULL,
    amount DEC(10, 2),
    transactionDate DATETIME,
    foreign key (fromAccountId) references Accounts(accountId),
    foreign key (toAccountId) references Accounts(accountId)
);

INSERT INTO Accounts(balance) VALUES (1000000),(500000);

-- /////////////////// Bài 1-2-3  ///////////////////
-- Viết một stored procedure để thực hiện một giao dịch chuyển tiền từ một tài khoản sang tài khoản khác. Stored procedure này cần đảm bảo rằng giao dịch là nguyên tử (atomic) và số dư của tài khoản nguồn không bị âm.
DELIMITER $$
CREATE PROCEDURE PRO_tran(inFromAccountId INT, inToAccountId INT, inAmount DOUBLE)
BEGIN
    START TRANSACTION;
    -- Kiểm tra sự tồn tại của tài khoản nhận
    IF (SELECT COUNT(*) FROM Accounts WHERE accountId = inToAccountId) = 0 THEN
    signal sqlstate '45000'
    set message_text = 'Tài khoản không tồn tại';
    -- Kiểm tra số dư không âm
    ELSEIF (SELECT balance FROM Accounts WHERE accountId = inFromAccountId) <= 0 THEN
    signal sqlstate '45000'
    set message_text = 'Số dư không đủ';
    -- Kiểm tra số dư lớn hơn số tiền chuyển
    ELSEIF(SELECT balance FROM Accounts WHERE accountId = inFromAccountId) < inAmount THEN
    signal sqlstate '45000'
    set message_text = 'Số dư không đủ';
    END IF;
    
    -- Trừ tiền người gửi
    UPDATE Accounts SET balance = balance - inAmount WHERE accountId = inFromAccountId;
    -- Cộng tiền người nhận
    UPDATE Accounts SET balance = balance + inAmount WHERE accountId = inToAccountId;
    COMMIT;
    
    -- Cập nhật giao dịch
	INSERT INTO Transactions(fromAccountId, toAccountId, amount, transactionDate)
	VALUES (inFromAccountId, inToAccountId, inAmount, NOW());
    
END $$
DELIMITER ;

CALL PRO_tran(2, 1 , 500000);
