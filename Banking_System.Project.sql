--1.Customers table – Stores bank customer information. 
    Create table  Customers (
    CustomerID int identity (1,1) PRIMARY KEY,
    FullName VARCHAR(100) not null ,
    DOB DATE,
    Email VARCHAR(100) unique,
    PhoneNumber VARCHAR(20),
    Address varchar (255),
    NationalID VARCHAR(50) unique,
    TaxID VARCHAR(50),
    EmploymentStatus VARCHAR(50),
    AnnualIncome DECIMAL(15,2),
    CreatedAt Datetime DEFAULT SYSDATETIME(),
	UpdatedAt Datetime DEFAULT SYSDATETIME())

 ;WITH Numbers AS
(
    SELECT TOP (500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Customers
(FullName, DOB, Email, PhoneNumber, Address, NationalID, TaxID, EmploymentStatus, AnnualIncome, CreatedAt, UpdatedAt)
SELECT
    -- FullName unique, FirstName + LastName + number
    CONCAT(
        CASE (ABS(CHECKSUM(NEWID())) % 10)
            WHEN 0 THEN 'Alex' WHEN 1 THEN 'John' WHEN 2 THEN 'Emma' WHEN 3 THEN 'Olivia'
            WHEN 4 THEN 'Liam' WHEN 5 THEN 'Sophia' WHEN 6 THEN 'Noah' WHEN 7 THEN 'Ava'
            WHEN 8 THEN 'Ethan' ELSE 'Mia' END,
        ' ',
        CASE (ABS(CHECKSUM(NEWID())) % 10)
            WHEN 0 THEN 'Smith' WHEN 1 THEN 'Johnson' WHEN 2 THEN 'Williams' WHEN 3 THEN 'Brown'
            WHEN 4 THEN 'Jones' WHEN 5 THEN 'Garcia' WHEN 6 THEN 'Miller' WHEN 7 THEN 'Davis'
            WHEN 8 THEN 'Martinez' ELSE 'Hernandez' END,
        CAST(n AS VARCHAR)
    ),

    -- DOB: 18–70 yosh oralig‘ida random
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % (365*52) + 365*18), GETDATE()),

    -- Email unique
    CONCAT('user', n, '@examplebank.com'),

    -- PhoneNumber unique
    CONCAT('+9989', RIGHT('00000000' + CAST(n AS VARCHAR), 8)),

    -- Address unique
    CONCAT(n, ' Main Street, City', CAST((ABS(CHECKSUM(NEWID())) % 50 + 1) AS VARCHAR)),

    -- NationalID unique
    CONCAT('NID', RIGHT('0000000' + CAST(n AS VARCHAR), 7)),

    -- TaxID unique
    CONCAT('TAX', RIGHT('0000000' + CAST(n AS VARCHAR), 7)),

    -- EmploymentStatus random
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Employed'
        WHEN 1 THEN 'Self-Employed'
        WHEN 2 THEN 'Unemployed'
        ELSE 'Retired'
    END,

    -- AnnualIncome random 2000 – 150000
    CAST(2000 + (ABS(CHECKSUM(NEWID())) % 148000) AS DECIMAL(15,2)),

    -- CreatedAt random so‘nggi 2 yil ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 730), GETDATE()),

    -- UpdatedAt random so‘nggi 1 yil ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE())
FROM Numbers;
 
 select*from Customers

---2.Branches table – Bank branch details. 
   Create table Branches (
   BranchID int identity (1,1) PRIMARY KEY,
   BranchName varchar (200), 
   Address varchar (40), 
   City varchar (100), 
   State varchar (60),
   Country varchar (30),
   ManegerID int ,
   ContactNumber varchar (30))

 

   INSERT INTO Branches
(BranchName, Address, City, State, Country, ManegerID, ContactNumber)
VALUES
('Tashkent Central Branch', '123 Amir Temur St', 'Tashkent', 'Tashkent Region', 'Uzbekistan', 1, '+998901234567'),
('Samarkand Branch', '45 Registan St', 'Samarkand', 'Samarkand Region', 'Uzbekistan', 2, '+998902345678'),
('Bukhara Branch', '10 Lyabi Hauz St', 'Bukhara', 'Bukhara Region', 'Uzbekistan', 3, '+998903456789'),
('Fergana Branch', '78 Fargona St', 'Fergana', 'Fergana Region', 'Uzbekistan', 4, '+998904567890'),
('Namangan Branch', '5 Namangan St', 'Namangan', 'Namangan Region', 'Uzbekistan', 5, '+998905678901');

select*from Branches

--3.Accounts tabel – Stores customer bank accounts. 
    Create table Accounts (
	AccountID int identity (1,1) PRIMARY KEY, 
	CustomerID int References Customers(CustomerID),
	BranchID int References  Branches(BranchID) ,
	AccountType varchar (20) ,
	Balance Decimal (15,2), 
	Currency varchar (50), 
	Status varchar (100),
	CreatedDate Datetime DEFAULT SYSDATETIME())

;WITH Numbers AS
(
    SELECT TOP (1000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Accounts
(CustomerID, BranchID, AccountType, Balance, Currency, Status, CreatedDate)
SELECT
    n,  -- CustomerID 1–1000

    -- BranchID realistik, faraz qilaylik bankda 10 branch bor
    (ABS(CHECKSUM(NEWID())) % 10) + 1,

    -- AccountType realistik
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Savings'
        WHEN 1 THEN 'Checking'
        ELSE 'Business'
    END,

    -- Balance realistik 1000 – 1 000 000
    CAST(1000 + (ABS(CHECKSUM(NEWID())) % 999000) AS DECIMAL(15,2)),

    -- Currency
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'USD'
        WHEN 1 THEN 'EUR'
        WHEN 2 THEN 'GBP'
        ELSE 'UZS'
    END,

    -- Status
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Active'
        WHEN 1 THEN 'Dormant'
        ELSE 'Closed'
    END,

    -- CreatedDate random so‘nggi 365 kun ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE())
FROM Numbers;

select*from Accounts

----4.Transactions tabel – Logs all banking transactions.
	Create table Transactions (
	TransactionID int identity (1,1) primary key, 
    AccountID  int References Accounts(AccountID),
	TransactionType varchar (100),
	Amount decimal (15,2),
	Currency char (3) ,
	Date Datetime Default SYSDATETIME(),
	Status varchar (60),
    ReferenceNo varchar (50))
	
ALTER TABLE Transactions
ADD Country VARCHAR(50);

DECLARE @i INT = 1;

WHILE @i <= 3000
BEGIN
    INSERT INTO Transactions
    (AccountID, TransactionType, Amount, Currency, Date, Status, ReferenceNo, Country)
    VALUES (
        -- Random AccountID
        (ABS(CHECKSUM(NEWID())) % 50) + 1,
        -- Transaction Type
        CASE (ABS(CHECKSUM(NEWID())) % 4)
            WHEN 0 THEN 'Deposit'
            WHEN 1 THEN 'Withdrawal'
            WHEN 2 THEN 'Transfer'
            ELSE 'Payment'
        END,
        -- Random Amount 5000–20000 (shunda 10000+ ko‘p bo‘ladi)
        CAST((ABS(CHECKSUM(NEWID())) % 15001) + 5000 AS DECIMAL(15,2)),
        -- Currency
        CASE WHEN (ABS(CHECKSUM(NEWID())) % 2)=0 THEN 'USD' ELSE 'EUR' END,
        -- Random Date last 30 days
        DATEADD(MINUTE, -(ABS(CHECKSUM(NEWID())) % (30*24*60)), GETDATE()),
        -- Status
        'Completed',
        -- Random reference
        LEFT(NEWID(), 8),
        -- Random Country
        CASE (ABS(CHECKSUM(NEWID())) % 3)
            WHEN 0 THEN 'USA'
            WHEN 1 THEN 'UK'
            ELSE 'Germany'
        END
    );

    SET @i += 1;
END

select*from transactions

 ----5 Employees tabel – Stores bank staff details. 
	 
  Create table Employees (
  EmployeeID int identity (1,1) primary key, 
  BranchID int References  Branches(BranchID),
  FullName varchar (200) not null, 
  Position varchar (100) not null,
  Department varchar (50) not null,
  Salary Decimal (15,2) , 
  HireDate Date, 
  Status varchar (60))

  ;WITH Numbers AS
(
    SELECT TOP (50)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Employees
(BranchID, FullName, Position, Department, Salary, HireDate, Status)
SELECT
    (ABS(CHECKSUM(NEWID())) % 5) + 1,
    CHOOSE((n % 15) + 1,
        'Ali','Vali','Hasan','Husan','Aziz','Jasur','Bekzod','Sardor',
        'Dilshod','Umid','Shahzod','Oybek','Mirjalol','Jamshid','Akmal')
    + ' ' +
    CHOOSE(((n*7) % 15) + 1,
        'Karimov','Aliyev','Rasulov','Tursunov','Ismoilov','Akbarov','Sobirov',
        'Qodirov','Yusupov','Xudoyberdiyev','Abdullayev','Salimov',
        'Nazarov','Ergashev','Mamajonov'),
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'Manager'
        WHEN 1 THEN 'Teller'
        WHEN 2 THEN 'Customer Service'
        WHEN 3 THEN 'Loan Officer'
        ELSE 'Security'
    END,
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'Operations'
        WHEN 1 THEN 'Finance'
        WHEN 2 THEN 'Customer Service'
        WHEN 3 THEN 'IT'
        ELSE 'Security'
    END,
    CAST(3000 + (ABS(CHECKSUM(NEWID())) % 7000) AS DECIMAL(15,2)),
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 3650), GETDATE()),
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Active'
        WHEN 1 THEN 'On Leave'
        ELSE 'Resigned'
    END
FROM Numbers;

select*from Employees

---6.CreditCards tabel – Customer credit card details. 
    Create table CreditCards (	
    CardID int identity (1,1) primary key, 
    CustomerID int References Customers (CustomerID ),
    CardNumber varchar (20) UNIQUE, 
    CardType varchar (20),  
    CVV varchar(5),  
    ExpiryDate Date, 
    CriditLimit Decimal (15,2), 
	Status varchar (40) )


;WITH Numbers AS
(
    SELECT TOP (400)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO CreditCards
(CustomerID, CardNumber, CardType, CVV, ExpiryDate, CriditLimit, Status)
SELECT
    n,  -- CustomerID = 1–400

    -- CardNumber 16-raqamli string
    CONCAT(
        CASE (ABS(CHECKSUM(NEWID())) % 2)
            WHEN 0 THEN '4'  -- Visa
            ELSE '5'         -- MasterCard
        END,
        RIGHT('0000000000000000' + CAST((ABS(CHECKSUM(NEWID())) % 1000000000000000) AS VARCHAR(15)), 15)
    ),

    -- CardType
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Visa'
        WHEN 1 THEN 'MasterCard'
        ELSE 'Amex'
    END,

    -- CVV
    RIGHT('000' + CAST((ABS(CHECKSUM(NEWID())) % 999) AS VARCHAR(3)),3),

    -- ExpiryDate 1–5 yil keyin
    DATEADD(YEAR, (ABS(CHECKSUM(NEWID())) % 5) + 1, GETDATE()),

    -- Limit 1000–50000
    CAST(1000 + (ABS(CHECKSUM(NEWID())) % 49000) AS DECIMAL(15,2)),

    -- Status
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Active'
        WHEN 1 THEN 'Blocked'
        ELSE 'Expired'
    END
FROM Numbers;

select*from CreditCards

--7.CreditCardTransactions tabel – Logs credit card transactions. 
   Create table CreditCardTransactions (
   TransactionID int identity (1,1) primary key,
   CardID int References CreditCards(CardID),
   Merchant varchar (100) ,
   Amount decimal (15,2), 
   Currency char (10) ,
   Date Datetime Default SYSDATETIME(),
   Status varchar (30) )


;WITH Numbers AS
(
    SELECT TOP (1500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO CreditCardTransactions
(CardID, Merchant, Amount, Currency, Date, Status)
SELECT
    -- CardID 1 dan boshlanib, mavjud CreditCards ID’lari bo‘yicha repeat qilinadi
    ((n - 1) % (SELECT COUNT(*) FROM CreditCards)) + 1,

    -- Merchant random
    CASE (ABS(CHECKSUM(NEWID())) % 10)
        WHEN 0 THEN 'Amazon'
        WHEN 1 THEN 'Walmart'
        WHEN 2 THEN 'AliExpress'
        WHEN 3 THEN 'Apple Store'
        WHEN 4 THEN 'Starbucks'
        WHEN 5 THEN 'Uber'
        WHEN 6 THEN 'Netflix'
        WHEN 7 THEN 'Target'
        WHEN 8 THEN 'BestBuy'
        ELSE 'eBay'
    END,

    -- Amount 10–5000 random
    CAST(10 + (ABS(CHECKSUM(NEWID())) % 4990) AS DECIMAL(15,2)),

    -- Currency random va xilma-xil
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'USD'
        WHEN 1 THEN 'EUR'
        WHEN 2 THEN 'UZS'
        WHEN 3 THEN 'RUB'
        ELSE 'GBP'
    END,

    -- Date random so‘nggi 365 kun ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE()),

    -- Status random
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Completed'
        WHEN 1 THEN 'Pending'
        ELSE 'Failed'
    END
FROM Numbers;

select*from CreditCardTransactions
  
---8.️ OnlineBankingUsers tabel – Customers registered for internet banking. 
    Create table  OnlineBankingUsers (
	UserID int identity (1,1) primary key, 
	CustomerID int references Customers (customerID),
	Username varchar (100) , 
	PasswordHash varchar (200), 
	LastLogin Datetime )
	

;WITH Numbers AS
(
    SELECT TOP (350)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO OnlineBankingUsers
(CustomerID, Username, PasswordHash, LastLogin)
SELECT
    n,  -- CustomerID = 1–350

    -- Username realistik: FirstnameLastname + random raqam
    CONCAT(
        CASE (ABS(CHECKSUM(NEWID())) % 10)
            WHEN 0 THEN 'Alex'
            WHEN 1 THEN 'John'
            WHEN 2 THEN 'Emma'
            WHEN 3 THEN 'Olivia'
            WHEN 4 THEN 'Liam'
            WHEN 5 THEN 'Sophia'
            WHEN 6 THEN 'Noah'
            WHEN 7 THEN 'Ava'
            WHEN 8 THEN 'Ethan'
            ELSE 'Mia'
        END,
        CASE (ABS(CHECKSUM(NEWID())) % 10)
            WHEN 0 THEN 'Smith'
            WHEN 1 THEN 'Johnson'
            WHEN 2 THEN 'Williams'
            WHEN 3 THEN 'Brown'
            WHEN 4 THEN 'Jones'
            WHEN 5 THEN 'Garcia'
            WHEN 6 THEN 'Miller'
            WHEN 7 THEN 'Davis'
            WHEN 8 THEN 'Martinez'
            ELSE 'Hernandez'
        END,
        CAST((ABS(CHECKSUM(NEWID())) % 1000) AS VARCHAR)
    ),

    -- PasswordHash: random 10–15 belgili string (sha256 yoki simulyatsiya)
    LEFT(CONVERT(varchar(200), NEWID()), 15),

    -- LastLogin: random so‘nggi 365 kun ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE())
FROM Numbers;

select*from OnlineBankingUsers
 
	
----9.BillPayments tabel – Tracks utility bill payments.
    Create table BillPayments (
    PaymentID int identity (1,1) primary key,
    CustomerID int references Customers(CustomerID),
	BillerName varchar (100), 
	Amount decimal (15,2), 
	Date Datetime Default SYSDATETIME(),
	Status varchar (30))



;WITH Numbers AS
(
    SELECT TOP (800)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO BillPayments
(CustomerID, BillerName, Amount, Date, Status)
SELECT
    n,  -- CustomerID 1–800, takrorlanmasin

    -- BillerName realistik utility/online services
    CASE (ABS(CHECKSUM(NEWID())) % 10)
        WHEN 0 THEN 'Electricity Co.'
        WHEN 1 THEN 'Water Supply Ltd.'
        WHEN 2 THEN 'Gas Company'
        WHEN 3 THEN 'Internet Provider'
        WHEN 4 THEN 'Mobile Operator'
        WHEN 5 THEN 'Netflix'
        WHEN 6 THEN 'Spotify'
        WHEN 7 THEN 'Amazon Prime'
        WHEN 8 THEN 'Insurance Co.'
        ELSE 'City Taxes'
    END,

    -- Amount 10–2000 random
    CAST(10 + (ABS(CHECKSUM(NEWID())) % 1990) AS DECIMAL(15,2)),

    -- Date random so‘nggi 365 kun ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE()),

    -- Status realistik
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Completed'
        WHEN 1 THEN 'Pending'
        ELSE 'Failed'
    END
FROM Numbers;

select*from BillPayments

---10.MobileBankingTransactions – Tracks mobile banking activity. 
	Create table MobileBankingTransactions (
	TransactionID int identity (1,1) primary key, 
    CustomerID int references Customers(CustomerID),
	DeviceID int,
	AppVersion varchar (20),
	TransactionType varchar (50),
	Amount Decimal (15,2),
	Date Datetime Default SYSDATETIME())
 

;WITH Numbers AS
(
    SELECT TOP (900)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO MobileBankingTransactions
(CustomerID, DeviceID, AppVersion, TransactionType, Amount, Date)
SELECT
    n,  -- CustomerID 1–900

    n,  -- DeviceID 1–900, har bir foydalanuvchiga bir device

    -- AppVersion realistik mobil banking ilova versiyasi
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'v1.0.2'
        WHEN 1 THEN 'v1.1.0'
        WHEN 2 THEN 'v1.2.3'
        WHEN 3 THEN 'v2.0.1'
        ELSE 'v2.1.0'
    END,

    -- TransactionType realistik: Deposit, Transfer, Bill Payment, Mobile Top-up
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Deposit'
        WHEN 1 THEN 'Transfer'
        WHEN 2 THEN 'Bill Payment'
        ELSE 'Mobile Top-up'
    END,

    -- Amount random 10–5000
    CAST(10 + (ABS(CHECKSUM(NEWID())) % 4990) AS DECIMAL(15,2)),

    -- Date random so‘nggi 365 kun ichida
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 365), GETDATE())
FROM Numbers;

select*from MobileBankingTransactions

---11.Loans tabel – Stores loan details. 
    Create table Loans (
	LoanID int identity (1,1) primary key, 
	CustomerID int references Customers(CustomerID),
	LoanType varchar (50),
	Amount Decimal (15,2), 
	InterestRate Decimal (5,2),
	StartDate Date, 
	EndDate Date,
	Status varchar (50) )

;WITH Numbers AS
(
    SELECT TOP (250)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Loans
(CustomerID, LoanType, Amount, InterestRate, StartDate, EndDate, Status)
SELECT
    n,  -- CustomerID 1–250

    -- LoanType realistik
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Personal'
        WHEN 1 THEN 'Mortgage'
        WHEN 2 THEN 'Auto'
        ELSE 'Business'
    END,

    -- Amount realistik 1 000 – 500 000
    CAST(1000 + (ABS(CHECKSUM(NEWID())) % 499000) AS DECIMAL(15,2)),

    -- InterestRate realistik 5% – 20%
    CAST(5 + (ABS(CHECKSUM(NEWID())) % 16) AS DECIMAL(5,2)),

    -- StartDate so‘nggi 3 yil ichida random
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 1095), GETDATE()),

    -- EndDate: StartDate + 1–10 yil
    DATEADD(YEAR, (ABS(CHECKSUM(NEWID())) % 10) + 1, DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 1095), GETDATE())),

    -- Status realistik
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Active'
        WHEN 1 THEN 'Closed'
        ELSE 'Defaulted'
    END
FROM Numbers;

select*from Loans

---12.LoanPayments – Tracks loan repayments.
   
   Create table LoanPayments (
	PaymentID int identity (1,1) primary key, 
    LoanID int references Loans(LoanID),
	AmountPaid  Decimal (15,2),
    PaymentDate Datetime Default SYSDATETIME(), 
	RemainingBalance Decimal (15,2))

;WITH Numbers AS
(
    SELECT TOP (400)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO LoanPayments
(LoanID, AmountPaid, PaymentDate, RemainingBalance)
SELECT
    ((n.n - 1) % (SELECT COUNT(*) FROM Loans)) + 1,  -- LoanID mavjud rowlardan oladi

    CAST(100 + (ABS(CHECKSUM(NEWID())) % 49900) AS DECIMAL(15,2)),
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 730), GETDATE()),
    CAST(ABS(50000 - (ABS(CHECKSUM(NEWID())) % 50000)) AS DECIMAL(15,2))
FROM Numbers n;

select*from LoanPayments

---13.CreditScores tabel – Customer credit scores 
   Create table CreditScores (
   CustomerID int Primary Key REFERENCES Customers(CustomerID),
   CreditScore INT,
   UpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

 ;WITH Numbers AS
(
    SELECT TOP (500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO CreditScores
(CustomerID, CreditScore, UpdatedAt)
SELECT
    n,  -- CustomerID 1–500

    -- CreditScore 300–850 oralig'ida realistik
    300 + (ABS(CHECKSUM(NEWID())) % 551),

    -- UpdatedAt: so‘nggi 2 yil ichida har row turlicha
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 730), GETDATE())
FROM Numbers n;

select*from CreditScores

--14.DebtCollection tabel – Tracks overdue loans 
    Create table DebtCollection (
	DebtID int identity (1,1) primary key,
    CustomerID int REFERENCES Customers(CustomerID),
	AmountDue Decimal (15,2), 
	DueDate DATE, 
	CollectorAssigned varchar (100))

;WITH Numbers AS
(
    SELECT TOP (50)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO DebtCollection
(CustomerID, AmountDue, DueDate, CollectorAssigned)
SELECT
    n,  -- CustomerID 1–50

    -- AmountDue 1000–50,000 oralig'ida, takrorlanmas
    CAST(1000 + (ABS(CHECKSUM(NEWID())) % 49000) AS DECIMAL(15,2)),

    -- DueDate: so‘nggi 6 oy ichida turlicha
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 180), GETDATE()),

    -- CollectorAssigned: random 5–10 ta banking ishchisi nomi orasidan
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'Alice Johnson'
        WHEN 1 THEN 'Bob Smith'
        WHEN 2 THEN 'Carol Davis'
        WHEN 3 THEN 'David Lee'
        ELSE 'Eva Brown'
    END
FROM Numbers;

select*from DebtCollection 

---15.KYC (Know Your Customer) tabel – Stores customer verification info 

   Create table KYC (
   KYCID int identity (1,1) primary key,
   CustomerID int REFERENCES Customers(CustomerID),
   DocumentType varchar (30),
   DocumentNumber varchar (50),
   VerifiedBy int )

;WITH Numbers AS
(
    SELECT TOP (500)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO KYC
(CustomerID, DocumentType, DocumentNumber, VerifiedBy)
SELECT
    n,  -- CustomerID 1–500

    -- DocumentType: random realistik banking dokumentlar
    CASE (ABS(CHECKSUM(NEWID())) % 5)
        WHEN 0 THEN 'Passport'
        WHEN 1 THEN 'Driver License'
        WHEN 2 THEN 'National ID'
        WHEN 3 THEN 'Utility Bill'
        ELSE 'Bank Statement'
    END,

    -- DocumentNumber: random unik, 8–12 raqamli
    RIGHT('000000000000' + CAST(ABS(CHECKSUM(NEWID())) % 999999999999 AS VARCHAR(12)), 12),

    -- VerifiedBy: random 5 banking officer ID 1–5
    ((ABS(CHECKSUM(NEWID())) % 5) + 1)
FROM Numbers;

select*from KYC

---16.FraudDetection tabel – Flags suspicious transactions. 

   Create table FraudDetection (
   	FraudID int identity (1,1) Primary Key, 
	CustomerID int  REFERENCES Customers(CustomerID),
	TransactionID int REFERENCES Transactions(TransactionID),
	RiskLevel varchar (50), 
	ReportedDate DATETIME DEFAULT CURRENT_TIMESTAMP)


;WITH Numbers AS
(
    SELECT TOP (40)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO FraudDetection
(CustomerID, TransactionID, RiskLevel, ReportedDate)
SELECT
    n,  -- CustomerID 1–40

    -- TransactionID: Transactions jadvalidan mavjud ID lar ichida
    ((n.n - 1) % (SELECT COUNT(*) FROM Transactions)) + 1,

    -- RiskLevel: realistik
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Low'
        WHEN 1 THEN 'Medium'
        ELSE 'High'
    END,

    -- ReportedDate: so‘nggi 180 kun ichida turlicha
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 180), GETDATE())
FROM Numbers n;

select*from FraudDetection

---17.AML (Anti-Money Laundering) Cases – Investigates financial crimes.

   Create table AML (
   	CaseID int identity (1,1) primary key,
	CustomerID int references Customers(CustomerID),
	CaseType varchar (30), 
	Status varchar (100), 
	InvestigatorID int)

	;WITH Numbers AS
(
    SELECT TOP (20)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO AML
(CustomerID, CaseType, Status, InvestigatorID)
SELECT
    n,  -- CustomerID 1–20

    -- CaseType: realistik AML case turlari
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Suspicious Transaction'
        WHEN 1 THEN 'Structuring'
        WHEN 2 THEN 'Sanctions Violation'
        ELSE 'Fraudulent Account Activity'
    END,

    -- Status: takrorlanmas bo'lishi uchun ROW_NUMBER bilan offset qilinadi
    CASE n
        WHEN 1 THEN 'Open'
        WHEN 2 THEN 'In Review'
        WHEN 3 THEN 'Closed'
        WHEN 4 THEN 'Pending'
        WHEN 5 THEN 'Escalated'
        WHEN 6 THEN 'Resolved'
        WHEN 7 THEN 'Open'
        WHEN 8 THEN 'In Review'
        WHEN 9 THEN 'Closed'
        WHEN 10 THEN 'Pending'
        WHEN 11 THEN 'Escalated'
        WHEN 12 THEN 'Resolved'
        WHEN 13 THEN 'Open'
        WHEN 14 THEN 'In Review'
        WHEN 15 THEN 'Closed'
        WHEN 16 THEN 'Pending'
        WHEN 17 THEN 'Escalated'
        WHEN 18 THEN 'Resolved'
        WHEN 19 THEN 'Open'
        ELSE 'In Review'
    END,

    -- InvestigatorID: random 1–5 banking officer ID
    ((ABS(CHECKSUM(NEWID())) % 5) + 1)
FROM Numbers;

select*from AML

----18.RegulatoryReports – Stores financial reports for regulators

    Create table RegulatoryReports (
	ReportID int identity (1,1) primary key,
    ReportType varchar (100),
    SubmissionDate DATETIME DEFAULT GETDATE ())

	;WITH Numbers AS
(
SELECT TOP (10)
ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
FROM sys.objects a
CROSS JOIN sys.objects b
)
INSERT INTO RegulatoryReports
(ReportType, SubmissionDate)
SELECT
-- ReportType: real banking regulator report turlari
CASE n
WHEN 1 THEN 'Monthly Financial Statement'
WHEN 2 THEN 'AML Compliance Report'
WHEN 3 THEN 'Risk Assessment Report'
WHEN 4 THEN 'Internal Audit Report'
WHEN 5 THEN 'Capital Adequacy Report'
WHEN 6 THEN 'Liquidity Report'
WHEN 7 THEN 'Operational Risk Report'
WHEN 8 THEN 'Cybersecurity Incident Report'
WHEN 9 THEN 'Fraud Detection Report'
ELSE 'Regulatory Compliance Summary'
END,

-- SubmissionDate: har row uchun turlicha, so‘nggi 30 kun ichida  
DATEADD(DAY, - (n * 3), GETDATE())

FROM Numbers;

select*from RegulatoryReports

---19.Departments – Stores company departments.
	Create table Departments (
	DepartmentID int identity (1,1) primary key,
	DepartmentName varchar (200),
	ManagerID int)

;WITH Numbers AS
(
    SELECT TOP (8)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Departments
(DepartmentName, ManagerID)
SELECT
    -- DepartmentName: real bank bo‘limlari
    CASE n
        WHEN 1 THEN 'Retail Banking'
        WHEN 2 THEN 'Corporate Banking'
        WHEN 3 THEN 'Investment Banking'
        WHEN 4 THEN 'Risk Management'
        WHEN 5 THEN 'Compliance'
        WHEN 6 THEN 'Operations'
        WHEN 7 THEN 'IT & Technology'
        ELSE 'Human Resources'
    END,

    -- ManagerID: random 1–10
    ((ABS(CHECKSUM(NEWID())) % 10) + 1)
FROM Numbers;

select*from Departments

----20.Salaries – Employee p-1,1) primary key,
   Create table Salaries (
   SalaryID int identity (1,1) primary key,
   EmployeeID int references Employees (EmployeeID),
   BaseSalary decimal (12,2),
   Bonus decimal (10,2),
   PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP)
       	
;WITH Numbers AS
(
    SELECT TOP (80)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Salaries
(EmployeeID, BaseSalary, Bonus, PaymentDate)
SELECT
    -- EmployeeID: 1–50 oralig‘ida takrorlanadi
    ((n - 1) % 50) + 1,

    -- BaseSalary: har row uchun realistik, takrorlanmas bo‘lishga yaqin
    CAST(3000 + (n * 100) + (ABS(CHECKSUM(NEWID())) % 100) AS DECIMAL(12,2)),

    -- Bonus: 0–5000 oralig‘ida
    CAST((ABS(CHECKSUM(NEWID())) % 5000) + (n * 10) AS DECIMAL(10,2)),

    -- PaymentDate: har row turlicha, so‘nggi 12 oy ichida
    DATEADD(DAY, - (n * 3), GETDATE())
FROM Numbers;

select*from Salaries

----21.EmployeeAttendance – Tracks work hours.
   Create table EmployeeAttendance (
   AttendanceID int identity (1,1) primary key,
   EmployeeID int references Employees(EmployeeID),
   CheckInTime DATETIME ,
   CheckOutTime DATETIME ,
   TotalHours Decimal (5,2))

;WITH Numbers AS
(
    SELECT TOP (200)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO EmployeeAttendance
(EmployeeID, CheckInTime, CheckOutTime, TotalHours)
SELECT
    -- EmployeeID: 1–50 repeat bo‘lsin
    ((n - 1) % 50) + 1,

    -- CheckInTime: bugungi kundan oldingi 60 kun ichida tasodifiy vaqt (DATETIME)
    DATEADD(MINUTE, (ABS(CHECKSUM(NEWID())) % 480) + 480, DATEADD(DAY, - (n % 60), GETDATE())),

    -- CheckOutTime: CheckIn + 8–10 soat ish vaqti (DATETIME)
    DATEADD(MINUTE, 480 + (ABS(CHECKSUM(NEWID())) % 120), DATEADD(DAY, - (n % 60), GETDATE())),

    -- TotalHours: realistik ish soati 8–10 soat
    CAST(8 + (ABS(CHECKSUM(NEWID())) % 3) + (ABS(CHECKSUM(NEWID())) % 100)/100.0 AS DECIMAL(5,2))
FROM Numbers;

select*from EmployeeAttendance

---22.Investments – Stores customer investment details.
    Create table Investments (
	InvestmentID int identity (1,1) primary key, 
	CustomerID int references Customers(CustomerID),
	InvestmentType varchar (100),
    Amount decimal (15,2),
    ROI decimal (6,2), 
    MaturityDate DATETIME DEFAULT CURRENT_TIMESTAMP)

;WITH Numbers AS
(
    SELECT TOP (150)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Investments
(CustomerID, InvestmentType, Amount, ROI, MaturityDate)
SELECT
    -- CustomerID 1 dan tartib bilan (sizda 500 customer bo‘lsa cycle qiladi)
    ((n - 1) % 500) + 1,

    -- Real investment turlari
    CASE (n % 6)
        WHEN 0 THEN 'Fixed Deposit'
        WHEN 1 THEN 'Government Bonds'
        WHEN 2 THEN 'Mutual Fund'
        WHEN 3 THEN 'Stocks Portfolio'
        WHEN 4 THEN 'Retirement Plan'
        ELSE 'Gold Investment'
    END,

    -- Realistic summa: 1,000 – 50,000 oralig‘ida
    CAST(1000 + (ABS(CHECKSUM(NEWID())) % 49000) AS DECIMAL(15,2)),

    -- ROI: 3% – 18% oralig‘ida
    CAST(3 + (ABS(CHECKSUM(NEWID())) % 1500) / 100.0 AS DECIMAL(6,2)),

    -- har biri boshqa maturity date (takrorlanmaydi)
    DATEADD(DAY, n * 15, GETDATE())

FROM Numbers;

select*from Investments

---23.StockTradingAccounts – Customers trading stocks via bank.
   Create table STAccounts(
   AccountID int identity (1,1) primary key,
   CustomerID int references Customers (CustomerID),
   BrokerageFirm varchar (60),
   TotalInvested Decimal (18,2),
   CurrentValue Decimal (18,2))

;WITH Numbers AS
(
    SELECT TOP (100)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)

INSERT INTO STAccounts
(
    CustomerID,
    BrokerageFirm,
    TotalInvested,
    CurrentValue
)
SELECT
    -- CustomerID 1..100
    n,

    -- real brokerage firm nomlari
    CASE n % 6
        WHEN 0 THEN 'Charles Schwab'
        WHEN 1 THEN 'Fidelity Investments'
        WHEN 2 THEN 'Interactive Brokers'
        WHEN 3 THEN 'E-Trade'
        WHEN 4 THEN 'TD Ameritrade'
        ELSE 'Vanguard Brokerage'
    END,

    -- takrorlanmaydigan real summalar
    CAST(1000 + (n * 2750) AS DECIMAL(18,2)),

    -- profit / loss bilan real ko‘rinish
    CAST(1000 + (n * 2750) + ((n % 7 - 3) * 600) AS DECIMAL(18,2))

FROM Numbers;

select*from STAccounts

---24.ForeignExchange – Tracks forex transactions.
   Create table ForeignExchange (
   FXID int identity (1,1) primary key,
   CustomerID int references Customers (CustomerID),
   CurrencyPair varchar (10),
   ExchangeRate decimal (10,4) , 
   AmountExchanged decimal (15,2))


;WITH N AS
(
    SELECT TOP (120)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO ForeignExchange
(CustomerID, CurrencyPair, ExchangeRate, AmountExchanged)
SELECT
    -- CustomerID 1dan boshlansin
    n,

    -- real currency pairlar
    CASE n % 6
        WHEN 0 THEN 'USD/EUR'
        WHEN 1 THEN 'USD/GBP'
        WHEN 2 THEN 'USD/JPY'
        WHEN 3 THEN 'USD/CHF'
        WHEN 4 THEN 'USD/CAD'
        ELSE 'USD/AUD'
    END,

    -- 🔥 4 xonali aniqlik (REAL FX rate)
    ROUND(0.80 + RAND(CHECKSUM(NEWID())) * 1.50, 4),

    -- real amount
    ROUND(500 + RAND(CHECKSUM(NEWID())) * 100000, 2)

FROM N;

select*from ForeignExchange

---25. InsurancePolicies – Customer insurance plans.
   Create table InsurancePolicies (
   PolicyID int identity (1,1) primary key,
   CustomerID int references Customers(CustomerID),
   InsuranceType varchar (60),
   PremiumAmount decimal (12,2), 
   CoverageAmount decimal (15,2))

   ;WITH N AS
(
    SELECT TOP (120)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)

INSERT INTO InsurancePolicies
(CustomerID, InsuranceType, PremiumAmount, CoverageAmount)
SELECT
    -- CustomerID 1dan tartib bilan
    n,

    -- real insurance turlari
    CASE n % 6
        WHEN 0 THEN 'Health Insurance'
        WHEN 1 THEN 'Life Insurance'
        WHEN 2 THEN 'Auto Insurance'
        WHEN 3 THEN 'Home Insurance'
        WHEN 4 THEN 'Travel Insurance'
        ELSE 'Business Insurance'
    END,

    -- premium (50$ – 600$ oralig‘ida)
    ROUND(50 + (n * 7.35), 2),

    -- coverage (katta summa – real bank/insurance style)
    ROUND(10000 + (n * 1250.55), 2)

FROM N;

select*from InsurancePolicies

--26.Claims – Tracks insurance claims.
  Create table Claims (
  ClaimID int identity (1,1) primary key,
  PolicyID int references InsurancePolicies (PolicyID),
  ClaimAmount decimal (15,2), 
  Status varchar (100),
  FiledDate DATETIME DEFAULT CURRENT_TIMESTAMP)

  ;WITH N AS
(
    SELECT TOP (60)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Claims
(PolicyID, ClaimAmount, Status, FiledDate)
SELECT
    -- PolicyID 1dan tartib bilan
    n,

    -- ClaimAmount: 500$ - 50 000$ oralig'ida, real insurance style
    ROUND(500 + (n * 750.25), 2),

    -- Status real banking/insurance
    CASE n % 3
        WHEN 0 THEN 'Pending'
        WHEN 1 THEN 'Approved'
        ELSE 'Rejected'
    END,

    -- FiledDate har row uchun turlicha (so'nggi 180 kun ichida)
    DATEADD(DAY, - (n * 3), GETDATE())
FROM N;

select*from Claims

--27.UserAccessLogs – Security logs for banking system users.
  Create table UserAccessLogs (
  LogID int identity (1,1) primary key, 
  UserID int,
  ActionType varchar (100), 
  Timestamp DATETIME DEFAULT CURRENT_TIMESTAMP)


;WITH N AS
(
    SELECT TOP (400)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO UserAccessLogs
(UserID, ActionType, Timestamp)
SELECT
    -- UserID: 1 dan boshlansin, 400 ta user
    ((n - 1) % 350) + 1,  -- masalan sizda 350 ta OnlineBankingUsers bo'lsa

    -- ActionType: real banking online actions
    CASE n % 6
        WHEN 0 THEN 'Login'
        WHEN 1 THEN 'Logout'
        WHEN 2 THEN 'Password Change'
        WHEN 3 THEN 'Fund Transfer'
        WHEN 4 THEN 'Bill Payment'
        ELSE 'Account Update'
    END,

    -- Timestamp: har row uchun turlicha, so'nggi 180 kun ichida
    DATEADD(MINUTE, n * 37, DATEADD(DAY, - (n % 180), GETDATE()))
FROM N;
 
select*from UserAccessLogs


---28.CyberSecurityIncidents – Stores data breach or cyber attack cases
   Create table CyberSecurityIncidents (	
   IncidentID int identity (1,1) primary key , 
   AffectedSystem varchar (100), 
   ReportedDate DATETIME DEFAULT CURRENT_TIMESTAMP , 
   ResolutionStatus varchar (100))

;WITH N AS
(
    SELECT TOP (10)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
)
INSERT INTO CyberSecurityIncidents
(AffectedSystem, ReportedDate, ResolutionStatus)
SELECT
    -- AffectedSystem real banking IT systems
    CASE n
        WHEN 1 THEN 'Online Banking Platform'
        WHEN 2 THEN 'Mobile Banking App'
        WHEN 3 THEN 'ATM Network'
        WHEN 4 THEN 'Core Banking Server'
        WHEN 5 THEN 'Payment Gateway'
        WHEN 6 THEN 'Fraud Detection System'
        WHEN 7 THEN 'Internal Network'
        WHEN 8 THEN 'Customer Database'
        WHEN 9 THEN 'API Integration'
        ELSE 'Email System'
    END,

    -- ReportedDate har row turlicha (so'nggi 30 kun ichida)
    DATEADD(HOUR, n * 5, DATEADD(DAY, - (n * 3), GETDATE())),

    -- ResolutionStatus: real banking security
    CASE n % 3
        WHEN 0 THEN 'Investigating'
        WHEN 1 THEN 'Resolved'
        ELSE 'Mitigated'
    END
FROM N;

select*from CyberSecurityIncidents

---29.Merchants – Stores merchant details for bank partnerships.
    Create table Merchants (
	MerchantID int identity (1,1) primary key,
	MerchantName varchar (100) unique,
    Industry varchar (100), 
    Location varchar (100),
    CustomerID int,)

;WITH N AS
(
    SELECT TOP (60)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO Merchants
(MerchantName, Industry, Location, CustomerID)
SELECT
    -- O'zbek brendlari
    CASE n
        WHEN 1 THEN 'Artel'
        WHEN 2 THEN 'Ucell'
        WHEN 3 THEN 'Beeline Uzbekistan'
        WHEN 4 THEN 'UzAuto Motors'
        WHEN 5 THEN 'Chorsu Market'
        WHEN 6 THEN 'Grand Perfect Mall'
        WHEN 7 THEN 'Tashkent City'
        WHEN 8 THEN 'Uzbekistan Airways'
        WHEN 9 THEN 'Orient Finans Bank'
        WHEN 10 THEN 'Ipak Yuli Bank'
        WHEN 11 THEN 'UzCard'
        WHEN 12 THEN 'Apelsin (PayTech)'
        WHEN 13 THEN 'Asaka Bank'
        WHEN 14 THEN 'NBU Bank'
        WHEN 15 THEN 'Kapital Bank'
        WHEN 16 THEN 'Mega Planet'
        WHEN 17 THEN 'Next Mall'
        WHEN 18 THEN 'Samarkand Silk Road Hotel'
        WHEN 19 THEN 'Hilton Tashkent'
        WHEN 20 THEN 'Uzbektelecom'
        WHEN 21 THEN 'Payme'
        WHEN 22 THEN 'Click'
        WHEN 23 THEN 'MyTaxi Uzbekistan'
        WHEN 24 THEN 'Gipermarket Makro'
        WHEN 25 THEN 'Savdo Markazi Compass'
        WHEN 26 THEN 'Artel Electronics'
        WHEN 27 THEN 'Chashma Supermarket'
        WHEN 28 THEN 'Almalyk Mining'
        WHEN 29 THEN 'Fergana Textile'
        WHEN 30 THEN 'Navoi Gold Mining'
        WHEN 31 THEN 'UzExpresBank'
        WHEN 32 THEN 'Milliy Bank'
        WHEN 33 THEN 'Turon Bank'
        WHEN 34 THEN 'Agrobank'
        WHEN 35 THEN 'Samarkand Hotel'
        WHEN 36 THEN 'Bukhara Hotel'
        WHEN 37 THEN 'Silk Road Hotel Group'
        WHEN 38 THEN 'Mega Market'
        WHEN 39 THEN 'Tashkent Electronics'
        WHEN 40 THEN 'UzInfoCom'
        WHEN 41 THEN 'UzAuto Market'
        WHEN 42 THEN 'MyTaxi Tashkent'
        WHEN 43 THEN 'Paynet'
        WHEN 44 THEN 'ExpressPay'
        WHEN 45 THEN 'ClickPay'
        WHEN 46 THEN 'Uzmobile'
        WHEN 47 THEN 'Ozon.uz'
        WHEN 48 THEN 'Next Market'
        WHEN 49 THEN 'Artel Mobile'
        WHEN 50 THEN 'Mega Mall Samarkand'
        WHEN 51 THEN 'Hilton Bukhara'
        WHEN 52 THEN 'Sheraton Tashkent'
        WHEN 53 THEN 'Ramada Samarkand'
        WHEN 54 THEN 'Savdo Kompaniyasi Atlas'
        WHEN 55 THEN 'Navoi Electronics'
        WHEN 56 THEN 'UzFinance'
        WHEN 57 THEN 'Agro Market'
        WHEN 58 THEN 'Orient Travel'
        WHEN 59 THEN 'UzBank Online'
        ELSE 'Click Market'
    END,

    -- Industry
    CASE n % 6
        WHEN 0 THEN 'Retail'
        WHEN 1 THEN 'E-commerce'
        WHEN 2 THEN 'Telecom'
        WHEN 3 THEN 'Utilities'
        WHEN 4 THEN 'Travel'
        ELSE 'Hospitality'
    END,

    -- Location: O'zbekiston shaharlar
    CASE n % 10
        WHEN 0 THEN 'Tashkent'
        WHEN 1 THEN 'Samarkand'
        WHEN 2 THEN 'Bukhara'
        WHEN 3 THEN 'Fergana'
        WHEN 4 THEN 'Namangan'
        WHEN 5 THEN 'Andijan'
        WHEN 6 THEN 'Navoi'
        WHEN 7 THEN 'Jizzakh'
        WHEN 8 THEN 'Kokand'
        ELSE 'Termez'
    END,

    -- CustomerID: 1 dan 60 ga
    n
FROM N;

select*from Merchants

--30.MerchantTransactions – Logs merchant banking transactions
    Create table MerchantTransactions (
	TransactionID int identity (1,1) primary key, 
	MerchantID int references Merchants (MerchantID) not null,
	Amount decimal (15,2) not null, 
    PaymentMethod varchar (100), 
    Date DATETIME DEFAULT Getdate())

;WITH N AS
(
    SELECT TOP (372)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a
    CROSS JOIN sys.objects b
)
INSERT INTO MerchantTransactions
(MerchantID, Amount, PaymentMethod, Date)
SELECT
    -- MerchantID 1 dan 60 gacha, aylanish bilan
    ((n - 1) % 60) + 1,

    -- Amount: kichik va katta to'lovlarni realistik tasodifiy qilish
    CASE 
        WHEN n % 4 = 0 THEN CAST(ROUND(RAND(CHECKSUM(NEWID())) * (5000000-200000) + 200000, 2) AS DECIMAL(15,2))
        ELSE CAST(ROUND(RAND(CHECKSUM(NEWID())) * (200000-10000) + 10000, 2) AS DECIMAL(15,2))
    END,

    -- PaymentMethod: turlicha
    CASE n % 5
        WHEN 0 THEN 'Cash'
        WHEN 1 THEN 'Card'
        WHEN 2 THEN 'Payme'
        WHEN 3 THEN 'Click'
        ELSE 'Bank Transfer'
    END,

    -- Date: so'nggi 180 kun ichida tasodifiy sana va vaqt
    DATEADD(MINUTE, CAST(RAND(CHECKSUM(NEWID()))*1440 AS INT), DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 180), GETDATE()))
 FROM N;

select*from MerchantTransactions

---1.Top 3 Customers with the Highest Total Balance Across All Accounts 

 select top 3
 C.CustomerID,
 C.FullName,
 sum(A.Balance) as Total_Balance
 from Customers as C
 join Accounts as A
 on C.CustomerID=A.CustomerID
 group by C.CustomerID, C.FullName
 order by Total_Balance desc

---2.Customers Who Have More Than One Active Loan
 select 
 L.CustomerID,
 C.Fullname,
 COUNT(*) as ActivLoans
 from Loans as L
 join Customers as C
 on L.CustomerID=C.CustomerID
 where L.Status ='Active'
 group by L. CustomerID,C.Fullname
 having COUNT(*)>=1

---3.Transactions That Were Flagged as Fraudulent        
  select 
  C.CustomerID,
  C.FullName,
  T.Amount ,
  F.RiskLevel
  from FraudDetection as F
  join Customers as C
  on F.CustomerID=C.CustomerID
  join Transactions as T
  on F.TransactionID=T.TransactionID
  where T.Amount>10000 and  F.RiskLevel='High'
  order by T.Amount desc,C.CustomerID; 


---4.Total Loan Amount Issued Per Branch
 select
 A.Branchid,
 B.BranchName,
 sum(L.Amount) as TotalAmount
 from Loans as L
 join Accounts as A
 on L.CustomerID= A.CustomerID
 join Branches as B
 on A.BranchID=B.Branchid
 group by A.Branchid,
 B.BranchName
 order by TotalAmount desc
 
----5.•	Customers who made multiple large transactions (above $10,000) within 
---a short time frame (less than 1 hour apart)

  ;WITH LargeTransactions AS (
        SELECT
        c.CustomerID,
        c.FullName,
        tr.TransactionID,
        tr.Amount,
        tr.Date,
        LAG(tr.Date) OVER (PARTITION BY c.CustomerID ORDER BY tr.Date) AS PrevTransactionDate
        FROM Transactions tr
        JOIN Accounts a ON tr.AccountID = a.AccountID
        JOIN Customers c ON a.CustomerID = c.CustomerID
        WHERE tr.Amount > 10000 )
        select
        CustomerID,
        COUNT(*) AS SuspiciousTransactions,
	    FullName
        from LargeTransactions
        WHERE PrevTransactionDate IS NOT NULL
        AND DATEDIFF(MINUTE, PrevTransactionDate, Date) <= 60  
        GROUP BY CustomerID, FullName
        HAVING COUNT(*) >= 2; 

---6.Customers who have made transactions from different countries within 10 minutes,
--   a common red flag for fraud.

    WITH CountryCheck AS (
        SELECT
        c.CustomerID,
        tr.TransactionID,
		c.FullName,
        tr.Country,
        tr.Date,
        LAG(tr.Country) OVER (PARTITION BY c.CustomerID ORDER BY tr.Date) AS PrevCountry,
        LAG(tr.Date) OVER (PARTITION BY c.CustomerID ORDER BY tr.Date) AS PrevDate
        FROM Transactions tr
        JOIN Accounts a ON tr.AccountID = a.AccountID
        JOIN Customers c ON a.CustomerID = c.CustomerID)
    SELECT
    CustomerID,
	TransactionID,
    FullName,
    Country,
    PrevCountry,
    Date AS TransactionDate,
    DATEDIFF(MINUTE, PrevDate, Date) AS MinutesDiff
    FROM CountryCheck
    WHERE PrevCountry IS NOT NULL
    AND Country <> PrevCountry
    AND DATEDIFF(MINUTE, PrevDate, Date) <= 10
    ORDER BY CustomerID, Date;


















    








  








   











                          




