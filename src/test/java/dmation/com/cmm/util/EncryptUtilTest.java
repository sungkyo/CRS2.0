package egovframework.ionsoft.co.kr.cmm.util;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import org.junit.jupiter.api.Test;

class EncryptUtilTest {

    @Test
    void encryptAndDecryptPreserveAsciiText() {
        String value = "synthetic-password";

        assertEquals(value, EncryptUtil.decryptHmc(EncryptUtil.encryptHmc(value)));
    }

    @Test
    void encryptAndDecryptPreserveKoreanText() {
        String value = "\ud55c\uae00\ube44\ubc00\ubc88\ud638";

        assertEquals(value, EncryptUtil.decryptHmc(EncryptUtil.encryptHmc(value)));
    }

    @Test
    void encryptAndDecryptPreserveNullAndEmptyValues() {
        assertNull(EncryptUtil.encryptHmc(null));
        assertNull(EncryptUtil.decryptHmc(null));
        assertEquals("", EncryptUtil.encryptHmc(""));
        assertEquals("", EncryptUtil.decryptHmc(""));
    }
}
