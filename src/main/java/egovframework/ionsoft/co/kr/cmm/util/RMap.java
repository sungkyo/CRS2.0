package egovframework.ionsoft.co.kr.cmm.util;

import java.io.UnsupportedEncodingException;
import java.lang.reflect.Array;
import java.net.URLDecoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Hashtable;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.system.service.CustLogVO;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 파라미터  처리객체
 * RMap.java
 *
 * @author shyoun
 * @date 2017. 3. 19.
 */
public class RMap {

	/**Logger */
	private static final Logger logger = LoggerFactory.getLogger(RMap.class);

	/**serialVersionUID*/
	private static final long serialVersionUID = 1L;

	/**ParameterMap*/
	private Hashtable<String,Object> param;

	/**HttpSession*/
	private HttpSession httpSession;

	/**RDMap id*/
	private String id;

	/**HttpServletRequest */
	private HttpServletRequest request;

	/**
	 * 생성자
	 */
	public RMap() {
		this.param = new Hashtable<String,Object>();
	}

	/**
	 * 생성자
	 */
	public RMap(String id) {
		this.id = id;
		this.param = new Hashtable<String,Object>();
	}

	/**
	 * HttpServletRequest Setter
	 * @return
	 */
	public void setHttpServletRequest(HttpServletRequest request){
		this.request = request;
		this.httpSession = request.getSession(true);
	}

	/**
	 * HttpServletRequest Getter
	 * @return
	 */
	public HttpServletRequest getHttpServletRequest(){
		return request;
	}


	/**
	 * Getter
	 * @return
	 */
	public String getId() {
		return this.id;
	}

	/**
	 * Getter
	 * @return
	 */
	public Map<String, Object> getParam() {
		return param;
	}


	/**
	 * key 해당하는 value를 Object 타입으로 반환
	 * @param key
	 * @return
	 */
	public Object get(Object key){
		return param.get(key);
	}


	/**
	 * key 해당하는 value를 boolean 타입으로 반환
	 * @param s
	 * @return
	 */
	public boolean getBoolean(String key) {
		String value = this.getString(key);
		boolean flag = false;
		try {
			flag = (new Boolean(value)).booleanValue();
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return flag;
	}


	/**
	 * key 해당하는 value를 double 타입으로 반환
	 * @param key
	 * @return
	 */
	public double getDouble(String key) {
		String value = removeComma(getString(key));
		if (value.equals(""))
			return 0.0D;
		double num = 0.0D;
		try {
			num = Double.valueOf(value).doubleValue();
		} catch (Exception e) {
			num = 0.0D;
			logger.error(e.getMessage());
		}
		return num;
	}


	/**
	 * key 해당하는 value를 float 타입으로 반환
	 * @param key
	 * @return
	 */
	public float getFloat(String key) {
		return (float) getDouble(key);
	}


	/**
	 * key 해당하는 value를 int 타입으로 반환
	 * @param key
	 * @return
	 */
	public int getInt(String key) {
		double value = getDouble(key);
		return (int) value;
	}


	/**
	 * key 해당하는 value를 int 타입으로 반환, value가 0인경우 initVal 반환
	 * @param key
	 * @param initVal
	 * @return
	 */
	public int getInt(String key, int initVal) {
		int value = getInt(key);
		if (value == 0)
			value = initVal;
		return value;
	}


	/**
	 * key 해당하는 value를 long 타입으로 반환
	 * @param key
	 * @return
	 */
	public long getLong(String key) {
		String value = removeComma(getString(key));
		if (value.equals(""))
			return 0L;
		long lvalue = 0L;
		try {
			lvalue = Long.valueOf(key).longValue();
		} catch (Exception e) {
			lvalue = 0L;
			logger.error(e.getMessage());
		}
		return lvalue;
	}


	/**
	 * key 해당하는 value를 String 타입으로 반환
	 * @param key
	 * @return
	 */
	public String getString(String key) {
		String value = null;
		try {
			Object obj = param.get(key);
			if (obj == null) {
				return "";
			}

			Class<?> class1 = obj.getClass();
			if (class1.isArray()) {
				int i = Array.getLength(obj);
				if (i == 0) {
					value = "";
				} else {
					Object obj1 = Array.get(obj, 0);
					if (obj1 == null){
						value = "";
					}else{
						value = obj1.toString();
					}
				}
			} else {
				value = obj.toString();
			}
		} catch (Exception e) {
			value = "";
			logger.error(e.getMessage());
		}
		return value.trim();
	}


	/**
	 * key 해당하는 value를 String 타입으로 반환, value가 ""인경우 initVal 반환
	 * @param key
	 * @param initVal
	 * @return
	 */
	public String getString(String key, String initVal) {
		String result = getString(key);
		if ("".equals(result)){
			result = initVal;
		}
		return result;
	}


	/**
	 * key 해당하는 value를 Object 타입으로 반환
	 * @param key
	 * @return
	 */
	public Object getObject(String key) {
		Object value = null;
		try {
			value = (Object)param.get(key);
		}catch(Exception e) {
			value = null;
			logger.error(e.getMessage());
		}
		return value;
	}


	/**
	 * key 해당하는 value를 List<String> 타입으로 반환
	 * @param key
	 * @return
	 */
	@SuppressWarnings("unchecked")
	public List<String> getList(String key) {
		List<String> al = new ArrayList<String>();

		Object obj = param.get(key);
		if(obj != null){
			if(obj instanceof List){
				return (List<String>)obj;
			}
			try {
				Class<?> class1 = obj.getClass();
				if (obj != null) {
					if (class1.isArray()) {
						int i = Array.getLength(obj);
						if (i != 0) {
							for (int j = 0; j < i; j++) {
								Object obj1 = Array.get(obj, j);
								if (obj1 != null){
									al.add(obj1.toString());
								}
							}
						}
					}
					else {
						al.add(obj.toString());
					}
				}
			} catch (Exception e) {
				logger.error(e.getMessage());
			}
		}
		return al;
	}


	/**
	 * 날짜 데이터에서 구분을 제거하고 반환 
	 * @param key 키
	 */
	public String getDate( String key ) {

		return getDate( key, "" );
	}

	/**
	 * 날짜 데이터를 구분을 추가하여 반환 
	 * @param key 키
	 * @param gubun 날짜패턴
	 * @return
	 */
	public String getDate( String key, String gubun ) {

		return getDate(key, gubun, "");
	}

	/**
	 * 날짜 데이터를 구분을 추가하여 반환 
	 * @param key 키
	 * @param gubun 날짜패턴
	 * @return
	 */
	public String getDate( String key, String gubun, String temp ) {

		if("".equals(key) || getString( key ).equals("")){
			return temp;
		}

		String value = getString( key ).replaceAll("[-\\./]","");
		if( "".equals( gubun ) ) {
			return value;
		}else{

			if(value.length() < 8){
				return DateUtil.getFormatDate( value, gubun );
			}else{
				return DateUtil.getFormatDate( value.substring(0, 8), gubun );
			}
		}
	}


	/**
	 * key로 시작되는  value를 List<String> 타입으로 반환
	 * @param key
	 * @return
	 */
	@SuppressWarnings("unchecked")
	public List<String> getStartWithList(String s){
		List<String> al = new ArrayList<String>();
		Iterator<String> it = param.keySet().iterator();
		while(it.hasNext()){
			String key = it.next();
			if( key.startsWith(s) ){
				al.add(getString(key));
			}
		}
		return al;
	}


	/**
	 * key로 시작되는  value를 Map<String, String> 타입으로 반환
	 * @param key
	 * @return
	 */
	@SuppressWarnings("unchecked")
	public Map<String, String> getStartWithParam(String s){
		Map<String, String> result = new HashMap<String, String>();
		Iterator<String> it = param.keySet().iterator();
		while(it.hasNext()){
			String key = it.next();
			if( key.startsWith(s) ){
				result.put(key, getString(key));
			}
		}
		return result;
	}


	/**
	 * 입력받은 key값을 Camel표기법으로 변경하여 저장
	 */
	public Object put(String key, Object value) {
		return param.put(key, value);
	}


	/**
	 * 입력받은 key와 List<?> 타입의 값을 String[]로 변환하여 저장
	 * @param key
	 * @param valueList
	 */
	public void put(String key, List<?> valueList) {
		String as[] = new String[valueList.size()];
		for (int i = 0; i < valueList.size(); i++) {
			if (valueList.get(i) != null)
				as[i] = (String) valueList.get(i).toString();
			else
				as[i] = "";
		}
		param.put(key, as);
	}

	/**
	 * 입력받은 key와 value를 저장
	 * @param key
	 * @param value
	 */
	public void putObject(String key, Object value) {
		param.put(key, value);
	}


	/**
	 * String 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castString(String key) {
		boolean result = false;
		try {
			String val = this.getString(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
			logger.error(e.getMessage());
		}
		return result;
	}

	/**
	 * long 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castLong(String key) {
		boolean result = false;
		try {
			long val = this.getLong(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
			logger.error(e.getMessage());
		}
		return result;
	}

	/**
	 * int 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castInt(String key) {
		boolean result = false;
		try {
			int val = this.getInt(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
		}
		return result;
	}

	/**
	 * Float 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castFloat(String key) {
		boolean result = false;
		try {
			float val = this.getFloat(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
			logger.error(e.getMessage());
		}
		return result;
	}

	/**
	 * Double 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castDouble(String key) {
		boolean result = false;
		try {
			Double val = this.getDouble(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
			logger.error(e.getMessage());
		}
		return result;
	}

	/**
	 * boolean 타입으로 클래스 변경
	 * @param key
	 * @return
	 */
	public boolean castBoolean(String key) {
		boolean result = false;
		try {
			boolean val = this.getBoolean(key);
			this.put(key, val);
			result = true;
		} catch (Exception e) {
			result = false;
			logger.error(e.getMessage());
		}
		return result;
	}


	/**
	 * 암호화
	 * @param key
	 * @return
	 */
	public boolean castEncrypt(String key) {
		boolean result = false;
		try {
			String val = this.getString(key);
			if (!val.equals("")){
				val = EncryptUtil.encryptHmc(val);
				this.put(key, val);
				result = true;
			}
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}


	/**
	 * 복호화
	 * @param key
	 * @return
	 */
	public boolean castDecrypt(String key) {
		boolean result = false;
		try {
			String val = this.getString(key);
			if (!val.equals("")){
				val = EncryptUtil.decryptHmc(val);
				this.put(key, val);
				result = true;
			}
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}


	/**
	 * 암호화된 상태로 반환
	 * @param key
	 * @return
	 */
	public String getEncrypt(String key) {
		String result = "";
		try {
			String value = this.getString(key);
			if (!value.equals("")){
				result = EncryptUtil.encryptHmc(value);
			}
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}


	/**
	 * 복호화된 상태로 반환
	 * @param key
	 * @return
	 */
	public String getDecrypt(String key) {
		String result = "";
		try {
			String value = this.getString(key);
			if (!value.equals("")){
				result = EncryptUtil.decryptHmc(value);
			}
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}

	/**
	 * 그리드에서 넘어온 데이타 파싱
	 * @param key
	 * @return
	 */
	public ArrayList<DMap> parseGridJson(String key){

		ArrayList<DMap> result = new ArrayList<DMap>();
		String value = this.getString(key);
		if (!value.equals("")){

			JSONParser parser = new JSONParser();
			try {
				
				try {
					value = URLDecoder.decode(value, "UTF-8");
				} catch (UnsupportedEncodingException e1) {
					// TODO Auto-generated catch block
					e1.printStackTrace();
				}
				
				value = value.replace("&quot;", "\"");
				JSONArray objList = (JSONArray) parser.parse(value);

				if(objList != null && objList.size() > 0){
					for(Object obj : objList){
						DMap dmap = new DMap();
						String item = obj.toString();


						Map itemMap = (Map) parser.parse(item);
						Iterator<String> keys = itemMap.keySet().iterator();
						if(keys != null){
							while(keys.hasNext()){
								String k = keys.next();
								Object v = itemMap.get(k);

								if(v instanceof JSONObject){
									Map subMap = (Map) parser.parse(v.toString());
									Iterator<String> subkeys = subMap.keySet().iterator();
									if(subkeys != null){
										while(subkeys.hasNext()){
											String subk = subkeys.next();
											Object subv = subMap.get(subk);
											k += "_" + subk;
											v = subv.toString();
										}
									}
								}

								dmap.put(k, v);
							}
						}
						logger.debug(dmap.toString());
						result.add(dmap);
					}
				}
			} catch (ParseException e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}	


		}
		return result;
	}



	/**
	 * Object 타입의 세션변수을 저장한다.
	 * @param key
	 * @param value
	 */
	public void setSession(String key, Object value) {
		if(httpSession != null) {
			httpSession.setAttribute(key, value);
		}
	}


	/**
	 * String 타입의 세션변수을 저장한다.
	 * @param key
	 * @param value
	 */
	public void setSession(String key, String value) {
		if(httpSession != null) {
			httpSession.setAttribute(key, value);
		}
	}

	/**
	 * int 타입의 세션변수을 저장한다.
	 * @param key
	 * @param value
	 */
	public void setSession(String key, int value) {
		if(httpSession != null)	{
			httpSession.setAttribute(key, new Integer(value));
		}
	}

	/**
	 * String 타입의 세션변수을 가지고온다.
	 * @param key
	 * @return
	 */
	public String getSession(String key) {
		String value = "" ;
		if( httpSession != null ) {
			Object obj = httpSession.getAttribute(key);     
			if ( obj != null) {
				value = obj.toString();
			}
		}
		return value ;
	}

	/**
	 * int 타입의 세션변수을 가지고온다.(해당값이 없을때 default 로 돌려줄 값을 파라메터로 넘겨받아야 한다.)
	 * @param key
	 * @param defaultValue
	 * @return
	 */
	public int getSession(String key, int initVal) {
		int value = initVal;
		String s_value = this.getSession(key);
		if (!s_value.equals("")) {
			try {
				value = Integer.parseInt(s_value);
			} catch (Exception e) {
				value = initVal;
			}
		}
		return value;
	}

	/**
	 * 세션id 를 얻는다.
	 * @return
	 */
	public String getHttpSessionId() {
		String sessionId = "" ;
		if( httpSession != null ) {
			sessionId = httpSession.getId();
		}
		return sessionId;
	}

	/**
	 * session 객체를 반환한다.
	 * @return
	 */
	public HttpSession getHttpSession() {
		return this.httpSession;
	}


	/**
	 * 콤마(,) 제거
	 * @param str
	 * @return
	 */
	protected static String removeComma(String str) {
		if (str == null){
			return null;
		}
		if(str.indexOf(",") != -1) {
			StringBuffer stringbuffer = new StringBuffer();
			for (int i = 0; i < str.length(); i++) {
				char c = str.charAt(i);
				if (c != ',')
					stringbuffer.append(c);
			}
			return stringbuffer.toString();
		} else {
			return str;
		}
	}

	/**
	 * 고객정보조회기록 VO 생성
	 * @param 
	 * @return CustLogVO
	 */
	public CustLogVO getCustLogVO() {
		CustLogVO custLogVO = new CustLogVO();
		MenuAutrVO menuAutrVO = (MenuAutrVO) this.request.getAttribute("menuAutrVO");
		if (menuAutrVO != null) {
			custLogVO.setMenuPrefix(menuAutrVO.getMenuPrefix());
			custLogVO.setMenuUrl(menuAutrVO.getMenuUrl());
			custLogVO.setMenuCd(menuAutrVO.getMenuCd());
		}		
		UserVO userVO = LoginUtil.getAdminSession(request);
		String empNo = "GUEST";
		if (userVO != null && userVO.getEmpNo() != null) {
			empNo = userVO.getEmpNo();
		}
		custLogVO.setEmpNo(empNo);
		custLogVO.setFstId(empNo);

		return custLogVO;
	}


	/**
	 * RMap 객체 전체 출력
	 */
	@SuppressWarnings("unchecked")
	@Override
	public String toString() {

		return param.toString();
	}
}
