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
        System.debug('*** HTTP Request ***');
        System.debug(req); // System.HttpRequest[Endpoint=callout:Salesforce_Cross_Org/services/apexrest/Account/, Method=GET]

        // Send the HTTP request and get the response
        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug('*** HTTP Response ***');
        System.debug(res); // System.HttpResponse[Status=OK, StatusCode=200]

        List<Account> accList = new List<Account>();
        System.debug('Response code: ' + res.getStatusCode()); // Response code: 200

        if(res.getStatusCode() == 200) {
            String responseBody = res.getBody();
            System.debug('*** Response Body (Before Deserialization) ***');
            System.debug(responseBody);

            /******** Sample Response Body in JSON Format (Before Deserialization) ********
            [
                {
                    "attributes": {
                    "type": "Account",
                    "url": "/services/data/v66.0/sobjects/Account/001fj00001DQ44nAAD"
                    },
                    "Name": "Edge Communications",
                    "Type": "Customer - Direct",
                    "Phone": "(512) 757-6000",
                    "Website": "http://edgecomm.com",
                    "Rating": "Hot",
                    "Id": "001fj00001DQ44nAAD"
                },
                {
                    "attributes": {
                    "type": "Account",
                    "url": "/services/data/v66.0/sobjects/Account/001fj00001DQ44oAAD"
                    },
                    "Name": "Burlington Textiles Corp of America",
                    "Type": "Customer - Direct",
                    "AnnualRevenue": 350000000,
                    "Website": "www.burlington.com",
                    "Rating": "Warm",
                    "Id": "001fj00001DQ44oAAD"
                }
            ]
            */

            // Deserialize the JSON response into a list of AccountResponse objects
            List<AccountResponse> accountResponses = (List<AccountResponse>) JSON.deserialize(responseBody, List<AccountResponse>.class);
            System.debug('*** Response Body (After Deserialization) ***');
            System.debug(accountResponses);

            /******** Sample Response Body (After Deserialization) ********
            NOTE: The values are stored in the wrapper object with the types declared on AccountResponse, not as generic strings.
            (
                AccountResponse:[
                    AnnualRevenue=950000000, 
                    Id=001fj00001DQ44pAAD, 
                    Name=Pyramid Construction Inc.,
                    Phone=null, 
                    Rating=Warm, 
                    Type=Customer - Channel, 
                    Website=www.pyramid.com
                ], 
                AccountResponse:[
                    AnnualRevenue=50000000, 
                    Id=001fj00001DQ44qAAD, 
                    Name=Dickenson plc, 
                    Phone=(785) 241-6200, 
                    Rating=null, 
                    Type=Customer - Channel, 
                    Website=null
                ]
            )
            */

            List<Account> accounts = new List<Account>();
            for(AccountResponse accResp : accountResponses) {
                Account acc = new Account();
                System.debug('*** AccountResponse ***');
                System.debug(accResp);

                /******** Sample AccountResponse ********
                AccountResponse:[
                    AnnualRevenue=null, 
                    Id=001fj00001DQ44nAAD, 
                    Name=Edge Communications, 
                    Phone=(512) 757-6000, 
                    Rating=Hot, 
                    Type=Customer - Direct, 
                    Website=http://edgecomm.com
                ]
                */

                // Map the fields from the AccountResponse to the Account object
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