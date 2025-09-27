package com.checkdocs.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "app")
public class AppProperties {
    
    private Admin admin = new Admin();
    private Test test = new Test();
    
    public Admin getAdmin() {
        return admin;
    }
    
    public void setAdmin(Admin admin) {
        this.admin = admin;
    }
    
    public Test getTest() {
        return test;
    }
    
    public void setTest(Test test) {
        this.test = test;
    }
    
    public static class Admin {
        private String accessCode;
        
        public String getAccessCode() {
            return accessCode;
        }
        
        public void setAccessCode(String accessCode) {
            this.accessCode = accessCode;
        }
    }
    
    public static class Test {
        private String otp;
        
        public String getOtp() {
            return otp;
        }
        
        public void setOtp(String otp) {
            this.otp = otp;
        }
    }
}