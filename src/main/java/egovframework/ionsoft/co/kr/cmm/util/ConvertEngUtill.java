package egovframework.ionsoft.co.kr.cmm.util;

import org.apache.log4j.Logger;

/**
 * 한글발음대로 영어로 변환하는 유틸
 * @author P607001
 *
 */
public class ConvertEngUtill {

	/** 로거 */
	private static Logger logger = Logger.getLogger(ConvertEngUtill.class);
	
	
	final static String[]   cho = { "G", "Gg", "N", "D", "Dd", "R", "M", "B", "Bb", "S", "Ss", "O", "J", "Jj", "Ch", "K", "T", "P", "H" };
	final static String[]  jung = { "a", "ae", "ya", "yae", "eo", "e", "yeo", "ye", "o", "wa", "wae", "woi", "yo", "u", "weo", "we", "wi", "yu", "eu", "eui", "i" };
	final static String[] chong = { "", "g", "gg", "gs", "n", "nz", "nh", "d", "l", "lg", "lm", "lb", "ls", "lt", "lp", "lh", "m", "b", "bs", "s", "ss", "ng", "z", "ch", "k", "t", "p", "h" };

	
	/**
	 * 한글을 입력 받아 한글발음대로 영어를 반환
	 * @param str
	 * @return
	 */
	public static String toEng(String str) {
		if (str == null && "".equals(str)){
			return "";
		} 
		if (str != null && !"".equals(str)){
			String resultAry0[] = str.split(" ");
			str = "";
			if("충남".equals(resultAry0[0])) { 			resultAry0[0]="충청남도"; 		};
			if("경남".equals(resultAry0[0])) { 			resultAry0[0]="경상남도"; 		};
			if("전남".equals(resultAry0[0])) { 			resultAry0[0]="전라남도"; 		};
			if("충남".equals(resultAry0[0])) { 			resultAry0[0]="충청남도"; 		};
			if("경북".equals(resultAry0[0])) { 			resultAry0[0]="경상북도"; 		};
			if("전북".equals(resultAry0[0])) { 			resultAry0[0]="전라북도"; 		};
			if("로".equals(resultAry0[0])) { 			resultAry0[0]="전라북도"; 		};
			for(int i = 0;i<resultAry0.length;i++) {
				str += (i==0?"":" ")+resultAry0[i];
			}
		}  
		String result = "";
		String temp = "";
		int hanIdx, choIdx, jungIdx, chongInx;
		char c; 
		for (int i = 0; i < str.length(); i++) {
			c = str.charAt(i);
			hanIdx = (int)(c & 0xFFFF);
			boolean var1 = false;
			if(i>0) {
				var1 = (' '==str.charAt(i));//이전 공백여부 기능 체크
			}
			if (hanIdx >= 0xAC00 && hanIdx <= 0xD7A3) {
				
				//초성/중성/종성 인덱스 
				hanIdx = hanIdx - 0xAC00;
				choIdx = hanIdx / (21 * 28);
				hanIdx = hanIdx % (21 * 28);
				jungIdx = hanIdx / 28;
				chongInx = hanIdx % 28;
				
				temp = cho[choIdx] + jung[jungIdx] + chong[chongInx];
 
				if (temp.length() > 1 && temp.charAt(0) == 'O'){ 
					temp = ("" + temp.charAt(1)).toUpperCase() + temp.substring(2); 
				}
				result += temp;
				
			}else{
				result += c;
			}
		}
		String arg = "";
		result = result.trim();
		result = result.replace("SeoUlSi", "Seoul");//SeoUlTeugByeolSi 
		result = result.replaceAll("SeoUlTeugByeolSi", "Seoul");//BuSanGwangYeogSi 
		result = result.replaceAll("TeugByeolSi", "");//BuSanGwangYeogSi 
		result = result.replace("JigHalSi", "");//DaeGuJigHalSi  
		result = result.replace("GwangYeogSi", "");//BuSanGwangYeogSi 
		result = result.replace("BuSanSi", "Busan");//DaeGuJigHalSi DaeGuJigHalSi
		result = result.replace("DaeGu", "Daegu");//DaeGuJigHalSi 
		result = result.replace("DaeGuSi", "Daegu");//DaeGuJigHalSi 
		 
		String resultV = "";

		String resultAry[] = result.trim().split(" ");
		if(resultAry!=null) {
			
			for(int i=0;i<resultAry.length;i++) {
				String arg0 = "", arg1 = ""; 
				if(resultAry[i].length()>1) {
					arg0=resultAry[i].substring(0, 1).toUpperCase(); 
					arg1=resultAry[i].substring(1).toLowerCase(); 
					System.out.println("resultAry[i]="+resultAry[i]);
					resultV += (i==0?"":" ")+(arg0 + arg1);
				}
			}
			resultAry = resultV.split(" ");
			resultAry = toEngSub1(resultAry);
			resultV = "";
			for(int i=0;i<resultAry.length;i++) { 
				resultV += (i==0?"":" ")+(resultAry[i]);
			}
		}
		
		logger.debug(str + "-->" + resultV);
		return resultV;
	}
	
	public static String[] toEngSub1(String[] strAry) {
	//Incheon
		if("Seoul".equals(strAry[0])||"Busan".equals(strAry[0])
				||"Daegu".equals(strAry[0])||"Incheon".equals(strAry[0])
				||"Gwangju".equals(strAry[0])||"Ulsan".equals(strAry[0])) {
			if(strAry.length>=2) {
				strAry[1]=strAry[1].replaceAll("gu", "-gu");
				strAry[1]=strAry[1].replaceAll("-gu", "-gu");
				strAry[1]=strAry[1].replaceAll("--gu", "-gu");
			}
		}
		if("Gyeonggido".equals(strAry[0])||"Gangweondo".equals(strAry[0])
				||"Chungcheongnamdo".equals(strAry[0])||"Chungcheongbugdo".equals(strAry[0])
				||"Gyeongsangnamdo".equals(strAry[0])||"Gyeongsangbugdo".equals(strAry[0])
				||"Jeonranamdo".equals(strAry[0])||"Jeonrabugdo".equals(strAry[0]) ) {
			strAry[0]=strAry[0].replaceAll("do", "-do");
			strAry[0]=strAry[0].replaceAll("-do", "-do");
		}
		return strAry;
	}
	/**
	 * 한글을 입력 받아 한글발음대로 영어를 반환
	 * @param str
	 * @return
	 */
	public static String toSort(String str) {
		String[] engAry=str.split(" ");
		String engV = "";
		if(engAry.length>0){
			for(int ii=(engAry.length-1);ii>-1;ii--){
				
				engV += ii==(engAry.length-1)?""+engAry[ii]:" "+engAry[ii];
			}
		}
		return engV;
	}
}
