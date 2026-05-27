@RestResource(urlMapping='/Account/*')
global with sharing class AccountRestService {
    @HttpGet
    global static List<Account> getAccounts() {
        System.debug('Received GET request for Accounts');
        return [SELECT Id, Name, Type, AnnualRevenue, Phone, Website, Rating 
                FROM Account];
    }
}