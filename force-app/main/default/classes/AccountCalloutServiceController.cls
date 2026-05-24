public with sharing class AccountCalloutServiceController {
    // Wrapper class to store the response from the callout
    public class AccountResponse {
        public String Id;
        public String Name;
        public String Type;
        public Decimal AnnualRevenue;
        public String Phone;
        public String Website;
        public String Rating;
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts() {
        // Make a callout to the REST service to get the list of accounts
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Salesforce_Cross_Org/services/apexrest/Account/');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setMethod('GET');

        // Send the HTTP request and get the response
        Http http = new Http();
        HttpResponse res = http.send(req);

        List<Account> accList = new List<Account>();
        System.debug('Response code: ' + res.getStatusCode());
        System.debug('Response body: ' + res.getBody());

        if(res.getStatusCode() == 200) {
            String responseBody = res.getBody();
            System.debug('Response body: ' + responseBody);

            // Deserialize the JSON response into a list of AccountResponse objects
            List<AccountResponse> accountResponses = (List<AccountResponse>) JSON.deserialize(responseBody, List<AccountResponse>.class);
            System.debug('Deserialized account responses: ' + accountResponses);

            List<Account> accounts = new List<Account>();
            // Map the AccountResponse objects to Account objects
            for(AccountResponse accResp : accountResponses) {
                Account acc = new Account();
                acc.Id = accResp.Id;
                acc.Name = accResp.Name;
                acc.Type = accResp.Type;
                acc.AnnualRevenue = accResp.AnnualRevenue;
                acc.Phone = accResp.Phone;
                acc.Website = accResp.Website;
                acc.Rating = accResp.Rating;
                accounts.add(acc);
            }  
            return accounts;
        } else {
            System.debug('Error: ' + res.getStatus() + ' ' + res.getStatusCode());
        }
        return accList;
    }
}