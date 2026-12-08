/*
 * TastyBytes.DailySalesAgg: destination table of the SSIS package daily_sales_agg.dtsx
 *
 * The SMELT DDL does not create this table (FEEDBACK SMELT-04). It is reconstructed from the
 * package's OLE DB Destination metadata (column names, types, precision) and its column mapping:
 *   Aggregate.TruckID     -> TruckID        Aggregate.TotalAmount -> GrossRevenue
 *   Aggregate.SaleDate    -> SaleDate       Aggregate.TipAmount   -> TotalTips
 *   Aggregate.OrderCount  -> OrderCount     Aggregate.Quantity    -> ItemsSold
 *   LoadedAt is not mapped by the data flow, so it gets a load-time default.
 * Assumption (not in the package): one row per (SaleDate, TruckID), the aggregate's GROUP BY keys.
 */
CREATE TABLE TastyBytes.DailySalesAgg (
    SaleDate      DATE           NOT NULL,
    TruckID       INT            NOT NULL,
    OrderCount    INT            NULL,
    GrossRevenue  NUMERIC(18,4)  NULL,
    TotalTips     NUMERIC(18,4)  NULL,
    ItemsSold     INT            NULL,
    LoadedAt      DATETIME       NOT NULL CONSTRAINT DF_DailySalesAgg_LoadedAt DEFAULT GETDATE(),
    CONSTRAINT PK_DailySalesAgg PRIMARY KEY (SaleDate, TruckID)
);
