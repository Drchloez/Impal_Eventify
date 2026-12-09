package model;

public class BankTransferPayment implements PaymentMethod {

    @Override
    public void processPayment() {
        System.out.println("Paid using Bank Transfer");
    }
}
