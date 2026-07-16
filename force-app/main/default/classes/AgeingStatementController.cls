public class AgeingStatementController {

    public final Account acct { get; set; }
    public String emailVal { get; set; }
    public String cc { get; set; }
    public String emailSubject { get; set; }
    public String body { get; set; }
    public String firstName { get; set; }
    public List<c2g__codaInvoice__c> theInvoice { get; set; }
    public List<c2g__codaBankAccount__c> bankAccounts { get; set; }
    public User financeLead { get; set; }
    public Boolean showArabic { get; set; }

    private List<String> emailIds;
    private String[] ccAddresses = new String[] {};

    // Simple constructor for creating object of Attachment list and Attachment.
    public AgeingStatementController() {
    }

    public AgeingStatementController(ApexPages.StandardController controller) {

        this.acct = [
            SELECT Id, c2g__CODAFinanceContact__c, c2g__CODAFinanceContact__r.Email,
                   c2g__CODAFinanceContact__r.FirstName, Accounts_Contact__c,
                   Accounts_Contact__r.Email, Accounts_Contact__r.FirstName, Name, Finance_Lead__c,
                   Contact_1__r.Email, Contact_2__r.Email, Contact_3__r.Email, Contact_4__r.Email,
                   Contact_5__r.Email, Artwork_Contact__c, Finance_Contact__c, Marketing_Contact__c,
                   Artwork_Contact__r.Contact__r.Email, Finance_Contact__r.Contact__r.Email,
                   Finance_Contact__r.Contact__r.FirstName, Marketing_Contact__r.Contact__r.Email,
                   c2g__CODAFinanceContact__r.Inactive__c, Accounts_Contact__r.Inactive__c,
                   Contact_1__r.Inactive__c, Contact_2__r.Inactive__c, Contact_3__r.Inactive__c,
                   Contact_4__r.Inactive__c, Contact_5__r.Inactive__c,
                   Artwork_Contact__r.Contact__r.Inactive__c, Finance_Contact__r.Contact__r.Inactive__c,
                   Marketing_Contact__r.Contact__r.Inactive__c
            FROM Account
            WHERE Id = :ApexPages.currentPage().getParameters().get('id')
            LIMIT 1
        ];

        emailVal = '';
        firstName = 'Sir';

        // Primary TO: Finance Contact (role) or fallback to CODA Finance Contact
        if (acct.Finance_Contact__c != null && acct.Finance_Contact__r.Contact__r.Email != null) {
            firstName = acct.Finance_Contact__r.Contact__r.FirstName;
            if (acct.Finance_Contact__r.Contact__r.Inactive__c == false) {
                emailVal = acct.Finance_Contact__r.Contact__r.Email;
            }
            if (acct.c2g__CODAFinanceContact__c != null && acct.c2g__CODAFinanceContact__r.Inactive__c == false) {
                ccAddresses.add(acct.c2g__CODAFinanceContact__r.Email);
            }
        } else if (acct.c2g__CODAFinanceContact__c != null && acct.c2g__CODAFinanceContact__r.Email != null) {
            if (acct.c2g__CODAFinanceContact__r.Inactive__c == false) {
                emailVal = acct.c2g__CODAFinanceContact__r.Email;
                if (acct.c2g__CODAFinanceContact__r.FirstName != null) {
                    firstName = acct.c2g__CODAFinanceContact__r.FirstName;
                }
            }
        }

        financeLead = new User();
        theInvoice = new List<c2g__codaInvoice__c>();

        if (!Test.IsRunningTest()) {
            // SANDBOX
            /*theInvoice = [
                SELECT Id, Name, Sales_Invoice__c, c2g__InvoiceCurrency__r.Name, c2g__OwnerCompany__r.Id,
                       c2g__OwnerCompany__r.c2g__BankAccount__c, c2g__InvoiceDescription__c,
                       c2g__InvoiceTotal__c, c2g__InvoiceDate__c, c2g__OutstandingValue__c,
                       Age_In_Days__c, Days_Overdue__c
                FROM c2g__codaInvoice__c
                WHERE Id='a1wba000000r3z3AAA'
                ORDER BY c2g__InvoiceDate__c ASC
            ];  // a1wba000001M1PtAAK  -  KSA  
            // a1wba000000r3z3 - UAE  a1wba000000r3z3AAA
*/
            // PROD
            theInvoice = [
                SELECT Id, Name, Sales_Invoice__c, c2g__InvoiceCurrency__r.Name, c2g__OwnerCompany__r.Id,
                       c2g__OwnerCompany__r.c2g__BankAccount__c, c2g__InvoiceDescription__c,
                       c2g__InvoiceTotal__c, c2g__InvoiceDate__c, c2g__OutstandingValue__c,
                       Age_In_Days__c, Days_Overdue__c
                FROM c2g__codaInvoice__c
                WHERE c2g__Account__c = :ApexPages.currentPage().getParameters().get('id')
                    AND c2g__InvoiceStatus__c = 'Complete'
                    AND c2g__Transaction__c != null
                    AND (c2g__PaymentStatus__c = 'Unpaid' OR c2g__PaymentStatus__c = 'Part Paid')
                    AND c2g__OutstandingValue__c > 0   
                ORDER BY c2g__InvoiceDate__c ASC
            ];
        } else {
            // PROD
            theInvoice = [
                SELECT Id, Name, Sales_Invoice__c, c2g__InvoiceCurrency__c,
                       c2g__OwnerCompany__r.c2g__BankAccount__c, c2g__InvoiceDescription__c,
                       c2g__InvoiceTotal__c, c2g__InvoiceCurrency__r.Name, c2g__OwnerCompany__r.Id,
                       c2g__InvoiceDate__c, c2g__OutstandingValue__c, Age_In_Days__c, Days_Overdue__c
                FROM c2g__codaInvoice__c
                WHERE Id = 'a1wb0000000Zvdi'
                LIMIT 1
            ];
        }

        Set<Id> bankAccountId = new Set<Id>();

        if (!Test.IsRunningTest()) {
            if (acct.Finance_Lead__c != null) {
                financeLead = [
                    SELECT Name, Email, Title, Phone, Extension, MobilePhone
                    FROM User
                    WHERE Name = :acct.Finance_Lead__c
                ];
            }
        } else {
            financeLead = [
                SELECT Name, Email, Title, Phone, Extension, MobilePhone
                FROM User
                WHERE Id = '005b0000001vWYf'
            ];
        }

        cc = '';

        // CC: additional contacts 1-5
        addActiveContact(ccAddresses, acct.Contact_1__c, acct.Contact_1__r);
        addActiveContact(ccAddresses, acct.Contact_2__c, acct.Contact_2__r);
        addActiveContact(ccAddresses, acct.Contact_3__c, acct.Contact_3__r);
        addActiveContact(ccAddresses, acct.Contact_4__c, acct.Contact_4__r);
        addActiveContact(ccAddresses, acct.Contact_5__c, acct.Contact_5__r);

        if (financeLead != null && financeLead.Email != null) {
            ccAddresses.add(financeLead.Email);
            cc += financeLead.Email + ';';
        }

        if (acct.Artwork_Contact__c != null && acct.Artwork_Contact__r.Contact__r.Email != null
                && acct.Artwork_Contact__r.Contact__r.Inactive__c == false) {
            ccAddresses.add(acct.Artwork_Contact__r.Contact__r.Email);
        }

        if (acct.Marketing_Contact__c != null && acct.Marketing_Contact__r.Contact__r.Email != null
                && acct.Marketing_Contact__r.Contact__r.Inactive__c == false) {
            ccAddresses.add(acct.Marketing_Contact__r.Contact__r.Email);
        }

        emailSubject = 'The ENTERTAINER – Statement of Account & Payment Instructions - ' + acct.Name;
        Decimal total = 0;
        String statement = '';
        String bankAccountDetails = '';
        String paymentLink = '';

        for (c2g__codaInvoice__c theInvoice1 : theInvoice) {

            Datetime invdate = theInvoice1.c2g__InvoiceDate__c;
            String invDateOutput = invdate.format('dd-MM-yy');

            Decimal invOutstanding = theInvoice1.c2g__OutstandingValue__c.setScale(2);
            String invOutstandingOutput = invOutstanding.format();

            if (!invOutstandingOutput.contains('.')) {
                invOutstandingOutput = invOutstandingOutput + '.00';
            } else if (invOutstandingOutput.contains('.') && invOutstandingOutput.substringAfter('.').length() == 1) {
                invOutstandingOutput = invOutstandingOutput + '0';
            }

            String invOutstandingDays = '';
            if (theInvoice1.Days_Overdue__c <= 0) {
                invOutstandingDays = 'Not Overdue';
            } else {
                invOutstandingDays = '' + theInvoice1.Days_Overdue__c;
            }

            statement += '<tr><td style="font-family: Arial; font-size:12px;">' + acct.Name + '</td> <td style="font-family: Arial; font-size:12px;">' + theInvoice1.c2g__InvoiceCurrency__r.Name + '</td>  <td style="font-family: Arial; font-size:12px;">' + theInvoice1.Sales_Invoice__c + '</td> <td style="font-family: Arial; font-size:12px;">' + theInvoice1.c2g__InvoiceDescription__c + '</td> <td style="font-family: Arial; font-size:12px;text-align:right;">' + invDateOutput + '</td>  <td style="font-family: Arial; font-size:12px;text-align:right;">' + invOutstandingOutput + '</td>  <td style="font-family: Arial; font-size:12px;text-align:right;">' + invOutstandingDays + '</td></tr> ';

            total += theInvoice1.c2g__OutstandingValue__c;

            if (theInvoice1.c2g__OwnerCompany__r.c2g__BankAccount__c != null) {
                bankAccountId.add(theInvoice1.c2g__OwnerCompany__r.c2g__BankAccount__c);
            } else {
                bankAccountId.add('a18b00000007lNd');
            }

            if (theInvoice1.c2g__OwnerCompany__r.Id != 'a1Pb0000001xLRL' && theInvoice1.c2g__OwnerCompany__r.Id != 'a1Pb0000001xLRLEA2') {
                paymentLink = ' We also accept payment via payment link.';
            }
        }

        bankAccounts = [
            SELECT c2g__AccountName__c, c2g__BankName__c, c2g__AccountNumber__c, c2g__SWIFTNumber__c,
                   c2g__IBANNumber__c, c2g__BankAccountCurrency__c, c2g__BankAccountCurrency__r.Name
            FROM c2g__codaBankAccount__c
            WHERE Id IN :bankAccountId
        ];

        for (c2g__codaBankAccount__c bankAccount : bankAccounts) {
            String ibannum = '';
            if (bankAccount.c2g__IBANNumber__c != null) {
                ibannum = '' + bankAccount.c2g__IBANNumber__c;
            }

            bankAccountDetails += '<tr><td style="font-family: Arial; font-size:12px;"><table  style="border-color: grey; border-spacing: 0px; border-width: 1px;border-style: solid;width:350px;"  cellPadding="7"><tr height="20px"><td style="font-family: Arial; font-size:12px;background:#CCCCCC;"><b>' + bankAccount.c2g__BankAccountCurrency__r.Name + ' Payments To:</b>  </td></tr><tr><td><table><tr height="20px"><td style="font-family: Arial; font-size:12px;"><b>' + bankAccount.c2g__AccountName__c + '</b></td></tr><tr height="20px"><td style="font-family: Arial; font-size:12px;"> Bank Name: ' + bankAccount.c2g__BankName__c + ' </td></tr><tr height="20px"><td style="font-family: Arial; font-size:12px;"> Account Number: ' + bankAccount.c2g__AccountNumber__c + '</td></tr><tr height="20px"><td style="font-family: Arial; font-size:12px;"> SWIFT Number: ' + bankAccount.c2g__SWIFTNumber__c + '</td></tr><tr height="20px"><td style="font-family: Arial; font-size:12px;"> IBAN: ' + ibannum + ' </td></tr></table></td></tr></table></td></tr><tr style="height:15px;"><td>  </td></tr>';
        }

        Decimal totalOutstanding = total.setScale(2);
        String totalOutstandingOutput = totalOutstanding.format();

        if (!totalOutstandingOutput.contains('.')) {
            totalOutstandingOutput = totalOutstandingOutput + '.00';
        } else if (totalOutstandingOutput.contains('.') && totalOutstandingOutput.substringAfter('.').length() == 1) {
            totalOutstandingOutput = totalOutstandingOutput + '0';
        }

        showArabic = !theInvoice.isEmpty() && theInvoice.size() > 0
                && (theInvoice.get(0).c2g__OwnerCompany__r.Id == 'a1Pb0000001xLRL'
                    || theInvoice.get(0).c2g__OwnerCompany__r.Id == 'a1Pb0000001xLRLEA2'); // PROD  a1Pb0000001xLRL  a1Pb0000001xLRLEA2

        if (showArabic) {
            body = '<table ><tr><td style="font-family: Arial; font-size:12px;" align="right"> عزيزي العميل، </td></tr><tr height="15px"><td>  </td></tr> <tr><td style="font-family: Arial; font-size:12px;" align="right"> نأمل أن تكونوا بخير. </td></tr> <tr><td style="font-family: Arial; font-size:12px;" align="right">تجدون أدناه كشف الحساب الحالي الخاص بكم لدينا.</td></tr> <tr style="height:5px;"  ><td>  </td></tr> <tr><td align="right">        <table border="1" style="border-color: grey; border-spacing: 0px; border-width: 1px;border-style: solid;" cellPadding="7"> <tr  style="background:#CCCCCC;" height="20px">     <td style="font-family: Arial; font-size:12px;text-align:center;" width="250px"><b>Customer Name / أسم العميل  </b></td>      <td style="font-family: Arial; font-size:12px;text-align:center;"  width="98px"><b>Invoice Currency / العملة</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"><b>Invoice Number / رقم الفاتورة</b></td> <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"><b>Invoice Description / وصف الفاتورة</b></td>    <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"> <b>Invoice Date/ تاريخ الفاتورة</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="145px" ><b>Total Amount Outstanding / إجمالي المبلغ المستحق</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="145px"><b>Number of days overdue/ عدد الأيام المتأخرة</b></td> </tr> ' + statement + '<tr style="background:#CCCCCC;" height="20px"><td style="font-family: Arial; font-size:12px;"><b>Total / المبلغ الأجمالي</b></td><td> </td><td> </td><td></td><td></td><td style="font-family: Arial; font-size:12px;text-align:right;"><b>' + totalOutstandingOutput + '</b></td><td></td></tr></table></td></tr>  <tr style="height:15px;"  ><td>  </td></tr>  <tr><td style="font-family: Arial; font-size:12px;" align="right"> للتسهيل عليكم، تجدون أدناه بياناتنا المصرفية إلتمام عملية الدفع. يرجى التأكد من ذكر رقم (أرقام) الفاتورة عند تحويل المبلغ.  </td></tr> <tr style="height:15px;"  ><td>  </td></tr>' + bankAccountDetails + '<tr style="height:5px;"  ><td>  </td></tr><tr style="height:15px;"  ><td>  </td></tr>  <tr><td style="font-family: Arial; font-size:12px;" align="right">نقدر لكم اهتمامكم وسرعة مبادرتكم لسداد الفاتورة المستحقة. وفي حال تعذر سداد المبلغ المستحق فوراً، يرجى عدم التردد في التواصل معنا، حيث يسعدنا مناقشة ترتيبات دفع مناسبة كلما أمكن ذلك. </td></tr>   <tr style="height:15px;" ><td>  </td></tr>  <tr><td style="font-family: Arial; font-size:12px;" align="right">يرجى تجاهل هذه الرسالة في حال تم السداد خلال الـ 24 ساعة الماضية. </td></tr>   <tr style="height:15px;" ><td>  </td></tr> <tr><td style="font-family: Arial; font-size:12px;"  align="right"> مع خالص التحية،</td></tr> <tr><td style="font-family: Arial; font-size:12px;" align="right"> قسم مراقبة الائتمان في شركة "ذا إنترتينر" (The Entertainer)  </td></tr> <tr><td style="font-family: Arial; font-size:12px;" align="right">' + financeLead.Name + '</td></tr> <tr><td style="font-family: Arial; font-size:12px;" align="right">' + financeLead.Phone + '</td></tr> </table>';
        } else {
            body = '<table ><tr><td style="font-family: Arial; font-size:12px;"> Dear Merchant Partner, </td></tr>    <tr height="15px"><td>  </td></tr>  <tr><td style="font-family: Arial; font-size:12px;"> Hope you are doing well.</td></tr><tr><td style="font-family: Arial; font-size:12px;"> Below is your current statement of account with us. </td></tr> <tr style="height:5px;"  ><td>  </td></tr><tr><td><table border="1" style="border-color: grey; border-spacing: 0px; border-width: 1px;border-style: solid;" cellPadding="7"> <tr  style="background:#CCCCCC;" height="20px">     <td style="font-family: Arial; font-size:12px;text-align:center;" width="250px"><b>Customer Name</b></td>      <td style="font-family: Arial; font-size:12px;text-align:center;"  width="98px"><b>Invoice  Currency</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"><b>Invoice Number</b></td> <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"><b>Invoice Description</b></td>    <td style="font-family: Arial; font-size:12px;text-align:center;"  width="90px"> <b>Invoice Date</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="145px" ><b>Total Amount Outstanding</b></td>     <td style="font-family: Arial; font-size:12px;text-align:center;"  width="145px"><b>Number of days overdue</b></td> </tr> ' + statement + '<tr style="background:#CCCCCC;" height="20px"><td style="font-family: Arial; font-size:12px;"><b>Total</b></td><td> </td><td> </td><td></td><td></td><td style="font-family: Arial; font-size:12px;text-align:right;"><b>' + totalOutstandingOutput + '</b></td><td></td></tr></table></td></tr>   <tr style="height:15px;"  ><td>  </td></tr ><tr><td style="font-family: Arial; font-size:10pt;">For your convenience, our bank details are provided below for payment. When sending payments please ensure to quote our invoice number(s).</td></tr><tr><td height= "20px" style="color: white; font-size:10pt;">.</td></tr>  <tr style="height:15px;"  ><td>  </td></tr>' + bankAccountDetails + '<tr style="height:5px;"  ><td>  </td></tr><tr style="height:15px;"  ><td>  </td></tr><tr><td style="font-family: Arial; font-size:10pt;">We would appreciate your prompt attention to settling the outstanding invoice. If you are unable to clear the outstanding amount immediately, please do not hesitate to contact us&mdash;we would be happy to discuss suitable payment arrangements where feasible.</td></tr><tr><td height= "20px" style="color: white; font-size:10pt;">.</td></tr><tr><td style="font-family: Arial; font-size:10pt;">Kindly disregard this message if payment has been made within the last 24 hours.</td></tr><tr><td height= "20px" style="color: white; font-size:10pt;">.</td></tr>   <tr><td height= "20px" style="color: white; font-size:10pt;">.</td></tr><tr><td style="font-family: Arial; font-size:10pt;">Yours sincerely,</td></tr><tr><td style="font-family: Arial; font-size:10pt;"> The ENTERTAINER Credit Control </td></tr><tr><td style="font-family: Arial; font-size:10pt;">' + financeLead.Name + '</td></tr><tr><td style="font-family: Arial; font-size:10pt;">' + financeLead.Phone + '</td></tr> </table>';
        }
    }

    // Adds a contact's email to the CC list (and cc string) when the contact is set, has an email, and is active.
    private void addActiveContact(List<String> ccList, Id contactId, Contact contactRec) {
        if (contactId != null && contactRec != null && contactRec.Email != null && contactRec.Inactive__c == false) {
            ccList.add(contactRec.Email);
            cc += contactRec.Email + ';';
        }
    }

    // This action method is called from the send button.
    public void sendMail() {
        if (emailVal != '' && emailVal.length() > 0) {
            emailIds = emailVal.split(';');
        }

        Messaging.SingleEmailMessage mail = sendEmail(emailIds, ccAddresses, null, emailSubject, body);
        if (mail != null) {
            Messaging.SendEmailResult[] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Email Has Been Sent');
            ApexPages.addMessage(myMsg);

            createTask();
        }
    }

    public void createTask() {
        Decimal total = 0;
        String statement = '';
        for (c2g__codaInvoice__c theInvoice1 : theInvoice) {
            String invOutstandingDays = '';
            if (theInvoice1.Days_Overdue__c <= 0) {
                invOutstandingDays = 'Not Overdue';
            } else {
                invOutstandingDays = '' + theInvoice1.Days_Overdue__c;
            }

            Datetime invdate = theInvoice1.c2g__InvoiceDate__c;
            String invDateOutput = invdate.format('dd-MM-yy');
            statement += acct.Name + '. ' + theInvoice1.c2g__InvoiceCurrency__r.Name + '. ' + +theInvoice1.c2g__InvoiceCurrency__r.Name + '. ' + theInvoice1.Name + '. ' + theInvoice1.c2g__InvoiceDescription__c + '. ' + invDateOutput + '. ' + theInvoice1.c2g__OutstandingValue__c + '. ' + invOutstandingDays + '. \n';

            total += theInvoice1.c2g__OutstandingValue__c;
        }

        String bankAccountDetails = '';

        for (c2g__codaBankAccount__c bankAccount : bankAccounts) {
            String ibannum = '';
            if (bankAccount.c2g__IBANNumber__c != null) {
                ibannum = '' + bankAccount.c2g__IBANNumber__c;
            }

            bankAccountDetails += '\n' + bankAccount.c2g__BankAccountCurrency__r.Name + ' Payments To:' + bankAccount.c2g__AccountName__c + '\n Bank Name: ' + bankAccount.c2g__BankName__c + '\n  Account Number: ' + bankAccount.c2g__AccountNumber__c + '\n SWIFT Number: ' + bankAccount.c2g__SWIFTNumber__c + '\n IBAN: ' + ibannum + ' \n ';
        }

        Task task = new Task();
        task.WhatId = acct.Id;
        task.Type = 'Email';
        task.Subject = 'Account Statement ';
        task.Priority = 'Normal';
        task.Status = 'Completed';

        task.Description = 'To:' + emailVal + '\n \n Cc:' + cc + '\n \nSubject: ' + emailSubject + '\n \nBody:\n ' + 'Dear ' + firstName + ' , \n \n Please find below your current Statement of Account with us. We would appreciate prompt payment of the outstanding amounts. \n \n  Customer Name.     Invoice  Currency.     Invoice Number.     Invoice Description.     Invoice Date.     Total Amount.     Overdue Number of days overdue.  \n ' + statement + 'Total  :  ' + total + '\n \n For ease of reference, please find below our bank details to which payment should be made. When sending payments please ensure to quote our invoice number(s). We also accept payment via payment link. \n ' + bankAccountDetails + '\n \n We thank you for your cooperation.  \n \n If you have any queries please do not hesitate to contact us. \n \n Best Regards, \n \n ' + financeLead.Name + ' \n ' + financeLead.Title + '\n ' + financeLead.Phone + ' \n' + 'Ext - ' + financeLead.Extension + ' \n';
        insert task;
    }

    // From this method the actual mail is sent.
    private Messaging.SingleEmailMessage sendEmail(List<String> toMail, List<String> ccEmailIdList, List<String> bccEmailIdList, String strSubject, String strMsgBody) {
        List<Messaging.EmailFileAttachment> mailAttList = new List<Messaging.EmailFileAttachment>();
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(toMail);
        if (ccEmailIdList != null && ccEmailIdList.size() > 0) {
            email.setCcAddresses(ccEmailIdList);
        }

        email.setSubject(strSubject);
        email.setHtmlBody(strMsgBody);
        email.setSaveAsActivity(false);
        email.setReplyTo(financeLead.Email);
        email.setSenderDisplayName(financeLead.Name);

        Messaging.SendEmailResult[] sendResult;
        return email;
    }
}