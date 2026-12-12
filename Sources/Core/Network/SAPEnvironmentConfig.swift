import Foundation

struct SAPEnvironmentConfig {
    /// SAP BTP Integration Suite Cloud Connector Endpoint (Secured via FortiSASE / TLS 1.3)
    static let baseURL = URL(string: "https://api-sap-prod.almonairy.com.eg")!
    static let oauthTokenURL = URL(string: "https://auth-sap.almonairy.com.eg/oauth/token")!
    static let sapClient = "200"
    static let companyCode = "1000"
    
    enum ODataEndpoints {
        static let businessPartner = "/sap/opu/odata4/sap/api_business_partner/srvd_a2x/sap/businesspartner/0001/A_BusinessPartner"
        static let creditSegment = "/sap/opu/odata/sap/API_CREDIT_MANAGEMENT_SRV/A_CreditManagementAccount"
        static let productMaster = "/sap/opu/odata4/sap/api_product/srvd_a2x/sap/product/0002/Product"
        static let materialStock = "/sap/opu/odata/sap/API_MATERIAL_STOCK_SRV/A_MatlStkInAcctMod"
        static let salesOrderV4 = "/sap/opu/odata4/sap/api_sales_order/srvd_a2x/sap/salesorder/0001/SalesOrder"
        static let billingDocV4 = "/sap/opu/odata4/sap/api_billing_document/srvd_a2x/sap/billingdocument/0001/BillingDocument"
        static let customerReturnV4 = "/sap/opu/odata4/sap/api_customer_return/srvd_a2x/sap/customerreturn/0001/CustomerReturn"
        static let fieldSalesCustom = "/sap/opu/odata4/sap/zsd_field_sales_srv/srvd_a2x/sap/zsd_field_sales/0001"
    }
}
