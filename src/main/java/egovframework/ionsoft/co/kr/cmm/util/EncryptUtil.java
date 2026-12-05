package egovframework.ionsoft.co.kr.cmm.util;

import egovframework.ionsoft.co.kr.crypto.SeedOfb;

import egovframework.ionsoft.co.kr.system.service.LoginLogVO;
import egovframework.ionsoft.co.kr.system.service.PerDataLogVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

public final class EncryptUtil {


	
	/**
	 * 암호화 (hmcib)
	 * @param 
	 * @return String
	 */
	public static String encryptHmc(String str) {
		return new SeedOfb().encrypt(str);
	}
	
	/**
	 * 복호화 (hmcib)
	 * @param 
	 * @return String
	 */
	public static String decryptHmc(String str) {
		return new SeedOfb().decrypt(str);
	}
	

	
	
	
	
	/**기존시스템에서 사용하는 암복호화 공통메소드 START*/
	
	//시스템관리 > 로그인로그관리에서 사용
	public static void decrypt(LoginLogVO vo) {
		if (vo == null) return;		
		if (vo.getHdpNo() != null) vo.setHdpNo(EncryptUtil.decryptHmc(vo.getHdpNo()));
		if (vo.getEmail() != null) vo.setEmail(EncryptUtil.decryptHmc(vo.getEmail()));
		
	}

	//시스템관리 > 사용자등록관리에서 사용
	public static void encrypt(UserVO vo) {
		if (vo == null) return;		
		if (vo.getHdpNo() != null) vo.setHdpNo(EncryptUtil.encryptHmc(vo.getHdpNo()));
		if (vo.getEmail() != null) vo.setEmail(EncryptUtil.encryptHmc(vo.getEmail()));
		if (vo.getTelNo() != null) vo.setTelNo(EncryptUtil.encryptHmc(vo.getTelNo()));
	}
	
	public static void decrypt(UserVO vo) {
		if (vo == null) return;		
		if (vo.getHdpNo() != null) vo.setHdpNo(EncryptUtil.decryptHmc(vo.getHdpNo()));
		if (vo.getEmail() != null) vo.setEmail(EncryptUtil.decryptHmc(vo.getEmail()));	
		if (vo.getTelNo() != null) vo.setTelNo(EncryptUtil.decryptHmc(vo.getTelNo()));
	}

	//시스템관리 > 개인정보조회이력관리에서 사용
	public static void decrypt(PerDataLogVO vo) {
		if (vo == null) return;
		if (vo.getQueryParam() != null) vo.setQueryParam(EncryptUtil.decryptHmc(vo.getQueryParam()));		
	}

	
	/**기존시스템에서 사용하는 암복호화 공통메소드 END*/

}