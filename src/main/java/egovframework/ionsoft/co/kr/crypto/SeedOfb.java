package egovframework.ionsoft.co.kr.crypto;

import java.io.UnsupportedEncodingException;
import java.util.Arrays;
import java.util.Base64;

import com.hmcib.crypto.HmcCrypt;
import com.hmcib.crypto.SEED_KISA;

public class SeedOfb implements HmcCrypt {
    int[] roundKey = new int[32];
    private String SEPARATOR = "";
    private byte[] key = new byte[16];
    private byte[] iv = new byte[16];

    public SeedOfb() {}

    public void initKey(byte[] pKey) {
        initKey(pKey, null);
    }

    public void initKey(byte[] pKey, byte[] pIv) {
        if (pKey != null) {
            System.arraycopy(pKey, 0, this.key, 0, Math.min(pKey.length, this.key.length));
        }
        if (pIv != null) {
            System.arraycopy(pIv, 0, this.iv, 0, Math.min(pIv.length, this.iv.length));
        }
    }

    public void encrypt(byte[] data) {
        encrypt(data, data.length);
    }

    public void encrypt(byte[] data, int len) {
        byte[] szIV = new byte[16];
        byte[] szBuf = new byte[16];
        int blockCount = (data.length - 1) >> 4;
        Arrays.fill(this.roundKey, 0);
        SEED_KISA.InitVector();
        SEED_KISA.SeedRoundKey(this.roundKey, this.key);
        System.arraycopy(this.iv, 0, szIV, 0, szIV.length);

        for (int i = 0; i <= blockCount; i++) {
            int currentLen = (len < szIV.length) ? len : szIV.length;
            int offset = i << 4;
            System.arraycopy(szIV, 0, szBuf, 0, szBuf.length);
            len -= szIV.length;
            SEED_KISA.SeedEncrypt(szBuf, this.roundKey, szIV);
            for (int j = 0; j < currentLen; j++) {
                data[offset + j] = (byte) (data[offset + j] ^ szIV[j]);
            }
        }
    }

    public void decrypt(byte[] data) {
        encrypt(data);
    }

    public String encrypt(String str) {
        try {
            return encrypt(str, "EUC-KR");
        } catch (UnsupportedEncodingException e) {
            return str;
        }
    }

    public String encrypt(String str, String encoding) throws UnsupportedEncodingException {
        if (str == null) return null;
        if (str.length() == 0) return "";
        byte[] bytes = str.getBytes(encoding);
        byte[] data = new byte[bytes.length];
        Arrays.fill(data, (byte) 0);
        System.arraycopy(bytes, 0, data, 0, bytes.length);
        encrypt(data);
        return Base64.getEncoder().encodeToString(data);
    }

    public String decrypt(String str) {
        try {
            return decrypt(str, "EUC-KR");
        } catch (UnsupportedEncodingException e) {
            return str;
        }
    }

    public String decrypt(String str, String encoding) throws UnsupportedEncodingException {
        if (str == null) return null;
        if (str.length() == 0) return "";
        try {
            byte[] data = Base64.getDecoder().decode(str);
            decrypt(data);
            return new String(data, encoding);
        } catch (Exception e) {
            return str;
        }
    }
}
