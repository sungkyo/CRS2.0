package egovframework.ionsoft.co.kr.cmm.util;

import org.springframework.context.ApplicationContext;


public class BeanUtils {
	
	public static Object getBean(String beanId) {
		
		ApplicationContext applicationContext = ApplicationContextProvider.getApplicationContext();
		
		if(applicationContext == null) {
			throw new NullPointerException("Not initialize Spring ApplicationContext");
		}
		
		return applicationContext.getBean(beanId);
	}
}

