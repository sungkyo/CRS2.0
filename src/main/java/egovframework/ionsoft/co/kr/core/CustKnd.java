package egovframework.ionsoft.co.kr.core;

/**
 * 고객구분(CUST_KND) / 계좌구분(AC_TP) 판별 유틸
 *  - 신규 코드 : 01(개인), 02(법인), 03(개인-기타), 04(법인-기타)
 *  - 구  코드  : 1, 2, 3, 4 도 함께 허용
 */
public final class CustKnd {

    private CustKnd() {
    }

    public static boolean isPerson(String v) {
        return "01".equals(v) || "1".equals(v) || "03".equals(v) || "3".equals(v);
    }

    public static boolean isCorp(String v) {
        return "02".equals(v) || "2".equals(v) || "04".equals(v) || "4".equals(v);
    }
}
