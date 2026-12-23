package com.bankly;

import org.springframework.boot.SpringApplication;

public class TestBanklyApiApplication {

    public static void main(String[] args) {
        SpringApplication.from(BanklyApiApplication::main).with(TestcontainersConfiguration.class).run(args);
    }

}
