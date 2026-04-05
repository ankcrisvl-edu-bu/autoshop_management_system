/*Automotive Repair Management System 
for Patrick Auto Repair Shop
*/
CREATE TABLE Customer_T
(
    CustomerID      NUMBER(10,0)    NOT NULL,
    CustomerName    VARCHAR2(100)   NOT NULL,
    CustomerCPNumber VARCHAR2(15)   NOT NULL,
    CustomerAddress VARCHAR2(200)   NOT NULL,

    CONSTRAINT CustomerPK PRIMARY KEY (CustomerID),
    CONSTRAINT Customer_CP_UQ UNIQUE (CustomerCPNumber)
);

/*parent*/
CREATE TABLE Vehicle_T
(
    VehicleID          NUMBER(10,0)  NOT NULL,
    CustomerID         NUMBER(10,0)  NOT NULL,
    VehiclePlateNumber VARCHAR2(20)  NOT NULL,
    VehicleModel       VARCHAR2(50)  NOT NULL,
    VehicleYear        NUMBER(4,0)   NOT NULL,

    CONSTRAINT VehiclePK PRIMARY KEY (VehicleID),
    CONSTRAINT Vehicle_CustomerFK FOREIGN KEY (CustomerID)
        REFERENCES Customer_T (CustomerID)
        ON DELETE CASCADE,
    CONSTRAINT Vehicle_Plate_UQ UNIQUE (VehiclePlateNumber),
    CONSTRAINT Vehicle_Year_CHK CHECK (VehicleYear BETWEEN 1900 AND 2100)
);

/*subtype of vehicle(child)*/
CREATE TABLE Car_T
(
    VehicleID        NUMBER(10,0)  NOT NULL,
    TransmissionType VARCHAR2(20)  NOT NULL,
    FuelType         VARCHAR2(20)  NOT NULL,
    NumberOfDoors    NUMBER(2,0)   NOT NULL,

    CONSTRAINT CarPK PRIMARY KEY (VehicleID),
    CONSTRAINT Car_VehicleFK FOREIGN KEY (VehicleID)
        REFERENCES Vehicle_T (VehicleID)
        ON DELETE CASCADE,
    CONSTRAINT Car_Transmission_CHK CHECK
        (TransmissionType IN ('Automatic', 'Manual', 'CVT', 'Semi-Automatic')),
    CONSTRAINT Car_FuelType_CHK CHECK
        (FuelType IN ('Gasoline', 'Diesel', 'Electric', 'Hybrid', 'LPG')),
    CONSTRAINT Car_Doors_CHK CHECK (NumberOfDoors BETWEEN 2 AND 6)
);

/*subtype of vehicle(child)*/
CREATE TABLE Motorcycle_T
(
    VehicleID          NUMBER(10,0)  NOT NULL,
    EngineDisplacement VARCHAR2(20)  NOT NULL,
    CycleType          VARCHAR2(30)  NOT NULL,

    CONSTRAINT MotorcyclePK PRIMARY KEY (VehicleID),
    CONSTRAINT Motorcycle_VehicleFK FOREIGN KEY (VehicleID)
        REFERENCES Vehicle_T (VehicleID)
        ON DELETE CASCADE,
    CONSTRAINT Motorcycle_CycleType_CHK CHECK
        (CycleType IN ('Sport', 'Cruiser', 'Scooter', 'Off-Road', 'Touring', 'Standard'))
);

/*parent*/
CREATE TABLE Part_T
(
    PartID          NUMBER(10,0)  NOT NULL,
    PartName        VARCHAR2(100) NOT NULL,
    QuantityInStock NUMBER(10,0)  NOT NULL,
    UnitPrice       NUMBER(10,2)  NOT NULL,

    CONSTRAINT PartPK PRIMARY KEY (PartID),
    CONSTRAINT Part_Stock_CHK CHECK (QuantityInStock >= 0),
    CONSTRAINT Part_Price_CHK CHECK (UnitPrice >= 0)
);

/*subtype of part(child)*/
CREATE TABLE Consumable_T
(
    PartID          NUMBER(10,0)  NOT NULL,
    VolumeInLiters  NUMBER(5,2)   NOT NULL,
    ExpirationDate  DATE          NOT NULL,

    CONSTRAINT ConsumablePK PRIMARY KEY (PartID),
    CONSTRAINT Consumable_PartFK FOREIGN KEY (PartID)
        REFERENCES Part_T (PartID)
        ON DELETE CASCADE,
    CONSTRAINT Consumable_Volume_CHK CHECK (VolumeInLiters > 0)
);

/*subtype of part(child)*/
CREATE TABLE SparePart_T
(
    PartID         NUMBER(10,0)  NOT NULL,
    ManufacPartNo  VARCHAR2(50)  NOT NULL,

    CONSTRAINT SparePartPK PRIMARY KEY (PartID),
    CONSTRAINT SparePart_PartFK FOREIGN KEY (PartID)
        REFERENCES Part_T (PartID)
        ON DELETE CASCADE,
    CONSTRAINT SparePart_ManufacNo_UQ UNIQUE (ManufacPartNo)
);

CREATE TABLE ServiceType_T
(
    ServiceTypeID  NUMBER(10,0)   NOT NULL,
    ServiceName    VARCHAR2(100)  NOT NULL,
    Descript       VARCHAR2(255),
    LaborCost      NUMBER(10,2)   NOT NULL,

    CONSTRAINT ServiceTypePK PRIMARY KEY (ServiceTypeID),
    CONSTRAINT ServiceType_Name_UQ UNIQUE (ServiceName),
    CONSTRAINT ServiceType_LaborCost_CHK CHECK (LaborCost >= 0)
);

CREATE TABLE Order_T
(
    OrderID          NUMBER(10,0)  NOT NULL,
    CustomerID       NUMBER(10,0)  NOT NULL,
    OrderDate        DATE          DEFAULT SYSDATE NOT NULL,
    OrderTotalAmount NUMBER(10,2)  NOT NULL,
    OrderStatus      VARCHAR2(30)  NOT NULL,

    CONSTRAINT OrderPK PRIMARY KEY (OrderID),
    CONSTRAINT Order_CustomerFK FOREIGN KEY (CustomerID)
        REFERENCES Customer_T (CustomerID),
    CONSTRAINT Order_TotalAmount_CHK CHECK (OrderTotalAmount >= 0),
    CONSTRAINT Order_Status_CHK CHECK
        (OrderStatus IN ('Pending', 'Confirmed', 'Completed', 'Cancelled'))
);

CREATE TABLE OrderItem_T
(
    OrderID   NUMBER(10,0)  NOT NULL,
    PartID    NUMBER(10,0)  NOT NULL,
    Quantity  NUMBER(10,0)  NOT NULL,
    Subtotal  NUMBER(10,2)  NOT NULL,

    CONSTRAINT OrderItemPK PRIMARY KEY (OrderID, PartID),
    CONSTRAINT OrderItem_OrderFK FOREIGN KEY (OrderID)
        REFERENCES Order_T (OrderID)
        ON DELETE CASCADE,
    CONSTRAINT OrderItem_PartFK FOREIGN KEY (PartID)
        REFERENCES Part_T (PartID),
    CONSTRAINT OrderItem_Qty_CHK CHECK (Quantity > 0),
    CONSTRAINT OrderItem_Subtotal_CHK CHECK (Subtotal >= 0)
);

CREATE TABLE ServiceRecord_T
(
    ServiceRecordID  NUMBER(10,0)  NOT NULL,
    CustomerID       NUMBER(10,0)  NOT NULL,
    VehicleID        NUMBER(10,0)  NOT NULL,
    OrderID          NUMBER(10,0),
    DateReceived     DATE          NOT NULL,
    DateCompleted    DATE,
    Stat             VARCHAR2(30)  NOT NULL,
    TotalLaborCost   NUMBER(10,2)  DEFAULT 0 NOT NULL,
    TotalPartsCost   NUMBER(10,2)  DEFAULT 0 NOT NULL,
    Notes            VARCHAR2(500),

    CONSTRAINT ServiceRecordPK PRIMARY KEY (ServiceRecordID),
    CONSTRAINT ServiceRecord_CustomerFK FOREIGN KEY (CustomerID)
        REFERENCES Customer_T (CustomerID),
    CONSTRAINT ServiceRecord_VehicleFK FOREIGN KEY (VehicleID)
        REFERENCES Vehicle_T (VehicleID),
    CONSTRAINT ServiceRecord_OrderFK FOREIGN KEY (OrderID)
        REFERENCES Order_T (OrderID),
    CONSTRAINT ServiceRecord_Status_CHK CHECK
        (Stat IN ('Pending', 'In Progress', 'Completed', 'Cancelled')),
    CONSTRAINT ServiceRecord_LaborCost_CHK CHECK (TotalLaborCost >= 0),
    CONSTRAINT ServiceRecord_PartsCost_CHK CHECK (TotalPartsCost >= 0),
    CONSTRAINT ServiceRecord_Dates_CHK CHECK
        (DateCompleted IS NULL OR DateCompleted >= DateReceived)
);

CREATE TABLE PartsUsed_T
(
    ServiceRecordID  NUMBER(10,0)  NOT NULL,
    PartID           NUMBER(10,0)  NOT NULL,
    QuantityUsed     NUMBER(10,0)  NOT NULL,
    Subtotal         NUMBER(10,2)  NOT NULL,

    CONSTRAINT PartsUsedPK PRIMARY KEY (ServiceRecordID, PartID),
    CONSTRAINT PartsUsed_ServiceRecordFK FOREIGN KEY (ServiceRecordID)
        REFERENCES ServiceRecord_T (ServiceRecordID)
        ON DELETE CASCADE,
    CONSTRAINT PartsUsed_PartFK FOREIGN KEY (PartID)
        REFERENCES Part_T (PartID),
    CONSTRAINT PartsUsed_Qty_CHK CHECK (QuantityUsed > 0),
    CONSTRAINT PartsUsed_Subtotal_CHK CHECK (Subtotal >= 0)
);

CREATE TABLE RepairService_T
(
    ServiceRecordID  NUMBER(10,0)  NOT NULL,
    ServiceTypeID    NUMBER(10,0)  NOT NULL,
    LaborCost        NUMBER(10,2)  NOT NULL,
    HoursWorked      NUMBER(5,2)   NOT NULL,

    CONSTRAINT RepairServicePK PRIMARY KEY (ServiceRecordID, ServiceTypeID),
    CONSTRAINT RepairService_ServiceRecordFK FOREIGN KEY (ServiceRecordID)
        REFERENCES ServiceRecord_T (ServiceRecordID)
        ON DELETE CASCADE,
    CONSTRAINT RepairService_ServiceTypeFK FOREIGN KEY (ServiceTypeID)
        REFERENCES ServiceType_T (ServiceTypeID),
    CONSTRAINT RepairService_LaborCost_CHK CHECK (LaborCost >= 0),
    CONSTRAINT RepairService_Hours_CHK CHECK (HoursWorked > 0)
);

/*parent*/
CREATE TABLE Payment_T
(
    PaymentID      NUMBER(10,0)  NOT NULL,
    OrderID        NUMBER(10,0)  NOT NULL,
    PaymentDate    DATE          DEFAULT SYSDATE NOT NULL,
    TotalAmount    NUMBER(10,2)  NOT NULL,
    AmountPaid     NUMBER(10,2)  NOT NULL,
    PaymentStatus  VARCHAR2(30)  NOT NULL,
    PaymentMethod  VARCHAR2(30)  NOT NULL,

    CONSTRAINT PaymentPK PRIMARY KEY (PaymentID),
    CONSTRAINT Payment_OrderFK FOREIGN KEY (OrderID)
        REFERENCES Order_T (OrderID),
    CONSTRAINT Payment_TotalAmount_CHK CHECK (TotalAmount >= 0),
    CONSTRAINT Payment_AmountPaid_CHK CHECK (AmountPaid >= 0),
    CONSTRAINT Payment_Status_CHK CHECK
        (PaymentStatus IN ('Pending', 'Paid', 'Partial', 'Refunded', 'Cancelled')),
    CONSTRAINT Payment_Method_CHK CHECK
        (PaymentMethod IN ('Cash', 'GCash'))
);

/*subtype of payment(child)*/
CREATE TABLE Cash_T
(
    PaymentID     NUMBER(10,0)  NOT NULL,
    AmountOffer   NUMBER(10,2)  NOT NULL,
    ChangeAmount  NUMBER(10,2)  NOT NULL,

    CONSTRAINT CashPK PRIMARY KEY (PaymentID),
    CONSTRAINT Cash_PaymentFK FOREIGN KEY (PaymentID)
        REFERENCES Payment_T (PaymentID)
        ON DELETE CASCADE,
    CONSTRAINT Cash_AmountOffer_CHK CHECK (AmountOffer >= 0),
    CONSTRAINT Cash_Change_CHK CHECK (ChangeAmount >= 0)
);

/*subtype of payment(child)*/
CREATE TABLE GCash_T
(
    PaymentID    NUMBER(10,0)   NOT NULL,
    RefNumber    VARCHAR2(50)   NOT NULL,
    GCashName    VARCHAR2(100)  NOT NULL,
    GCashNumber  VARCHAR2(15)   NOT NULL,

    CONSTRAINT GCashPK PRIMARY KEY (PaymentID),
    CONSTRAINT GCash_PaymentFK FOREIGN KEY (PaymentID)
        REFERENCES Payment_T (PaymentID)
        ON DELETE CASCADE,
    CONSTRAINT GCash_RefNumber_UQ UNIQUE (RefNumber)
);

CREATE TABLE Mechanic_T
(
    MechanicID    NUMBER(10,0)   NOT NULL,
    MechanicName  VARCHAR2(100)  NOT NULL,
    CPNumber      VARCHAR2(15)   NOT NULL,
    HireDate      DATE           NOT NULL,

    CONSTRAINT MechanicPK PRIMARY KEY (MechanicID),
    CONSTRAINT Mechanic_CP_UQ UNIQUE (CPNumber),
    CONSTRAINT Mechanic_HireDate_CHK CHECK (HireDate <= SYSDATE)
);

CREATE TABLE MechanicSkill_T
(
    MechanicID     NUMBER(10,0)  NOT NULL,
    ServiceTypeID  NUMBER(10,0)  NOT NULL,
    SkillLevel     VARCHAR2(30)  NOT NULL,

    CONSTRAINT MechanicSkillPK PRIMARY KEY (MechanicID, ServiceTypeID),
    CONSTRAINT MechanicSkill_MechanicFK FOREIGN KEY (MechanicID)
        REFERENCES Mechanic_T (MechanicID)
        ON DELETE CASCADE,
    CONSTRAINT MechanicSkill_ServiceTypeFK FOREIGN KEY (ServiceTypeID)
        REFERENCES ServiceType_T (ServiceTypeID),
    CONSTRAINT MechanicSkill_Level_CHK CHECK
        (SkillLevel IN ('Beginner', 'Intermediate', 'Advanced', 'Expert'))
);

CREATE TABLE MechanicAssignment_T
(
    MechanicID       NUMBER(10,0)  NOT NULL,
    ServiceRecordID  NUMBER(10,0)  NOT NULL,
    DateAssigned     DATE          NOT NULL,
    HoursWorked      NUMBER(5,2)   NOT NULL,

    CONSTRAINT MechanicAssignmentPK PRIMARY KEY (MechanicID, ServiceRecordID),
    CONSTRAINT MechanicAssign_MechanicFK FOREIGN KEY (MechanicID)
        REFERENCES Mechanic_T (MechanicID)
        ON DELETE CASCADE,
    CONSTRAINT MechanicAssign_ServiceRecordFK FOREIGN KEY (ServiceRecordID)
        REFERENCES ServiceRecord_T (ServiceRecordID)
        ON DELETE CASCADE,
    CONSTRAINT MechanicAssign_Hours_CHK CHECK (HoursWorked > 0)
);

CREATE TABLE MechanicGeneralSkill_T
(
    MechanicID  NUMBER(10,0)   NOT NULL,
    Skill       VARCHAR2(100)  NOT NULL,

    CONSTRAINT MechanicGenSkillPK PRIMARY KEY (MechanicID, Skill),
    CONSTRAINT MechanicGenSkill_MechanicFK FOREIGN KEY (MechanicID)
        REFERENCES Mechanic_T (MechanicID)
        ON DELETE CASCADE
);