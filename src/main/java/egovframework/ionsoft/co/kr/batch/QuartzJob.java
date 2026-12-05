package egovframework.ionsoft.co.kr.batch;
import org.apache.log4j.Logger;
import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.quartz.QuartzJobBean;

import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.DateUtil;
import egovframework.ionsoft.co.kr.system.service.BatchService;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.impl.BatchDAO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;
import egovframework.ionsoft.co.kr.cmm.util.BeanUtils;
import java.net.InetAddress;
import org.springframework.context.ApplicationContext;
import java.net.UnknownHostException;

import javax.annotation.Resource;
 
@Service("quartz")
public class QuartzJob extends QuartzJobBean{

	/**로거*/
	private Logger logger = Logger.getLogger(this.getClass());
	
 
	@Autowired
	private BatchDAO batchDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	
	public static void quartzRun(String arg[]) {
		
		System.out.println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
	}

	@Override
	protected void executeInternal(JobExecutionContext arg0) throws JobExecutionException {

		logger.info("***********************************************************************************************************");
		logger.info("***************************** quartzRun START ******************************************************");
		
		try {
			
			String hostName = InetAddress.getLocalHost().getHostName();
			logger.debug("hostName >> " + hostName);
			DateUtil dt = new DateUtil();
			
			String baseDt = dt.getCurrentDateStr();
			RMap rmap = new RMap();
			rmap.put("batch_name", "CREATE_SYS_EMP");
			rmap.put("s_rpt_ym", baseDt.substring(0, 6));
			rmap.put("s_rpt_trty_dscd", "01");
			rmap.put("s_input_dscd", "I");
			rmap.put("out_msg_cd", "");
			rmap.put("out_msg", "");
			rmap.put("baseDt", baseDt);	
				//Job 실행
				runJob01(rmap); 
				runJob02(rmap); 
			
		} catch (Exception e) {
			e.printStackTrace();
			logger.debug(e.getMessage());
		}

		logger.info("****************************** quartzRun END *******************************************************");
		logger.info("***********************************************************************************************************");
	}
	
	/**
	 * 배치 실행
	 */
	public void runJob01(RMap rmap) {
		
		try {
			
			/**자원연결*/ 
System.out.println("batchDao="+batchDao);
			BatchService batchService = (BatchService)BeanUtils.getBean("batchService");
			System.out.println("batchService="+batchService);
			System.out.println("rmap="+rmap);
			batchService.creatBathCall(rmap);
		 
			
		} catch (Exception e) {
			e.printStackTrace();
			logger.debug(e.getMessage());
		}
	}

	public void runJob02(RMap rmap) {
		
		try {
			
			/**자원연결*/ 
 
SystemService systemService = (SystemService)BeanUtils.getBean("SystemService");
			 
			systemService.deleteMainData(rmap); // 삭제로직    2020.11.11ㅁ
			systemService.insertMainData(rmap); // INSERT로직    2020.11.11ㅁ 
		 
			
		} catch (Exception e) {
			e.printStackTrace();
			logger.debug(e.getMessage());
		}
	}
	 
}
