package model;

public class QRISPayment implements PaymentMethod {

    @Override
    public void processPayment() {
        System.out.println("Paid using QRIS");
    }
}
