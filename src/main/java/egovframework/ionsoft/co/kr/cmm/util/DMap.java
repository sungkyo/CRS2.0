package egovframework.ionsoft.co.kr.cmm.util;

import java.io.Serializable;
import java.lang.reflect.Array;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * DB Reulst 처리객체
 * DMap.java
 *
 * @author shyoun
 * @date 2017. 3. 19.
 */
public class DMap extends HashMap<String, Object> implements Serializable{

	/**Logger */
	private static final Logger logger = LoggerFactory.getLogger(DMap.class);

	/**serialVersionUID*/
	private static final long serialVersionUID = 1L;

	/**DMap id*/
	private String id;

	/**DMap ResultCode*/
	public String RESULT = null;
	
	/**DMap ResultMessage*/
	public String RESULT_MSG = null;
	

	/**
	 * 생성자
	 */
	public DMap() {
		super();
	}
	
	/**
	 * 생성자
	 * @param id 
	 */
	public DMap(String id) {
		super();
		this.id = id;
		this.RESULT = "";
		this.RESULT_MSG = "";
	}

	
	/**
	 * Getter
	 * @return
	 */
	public String getId() {
		return this.id;
	}

	
	/**
	 * key 해당하는 value를 Object 타입으로 반환
	 * @param key
	 * @return
	 */
	public Object get(Object key){
		return super.get(key);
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
			Object obj = super.get(key);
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
			e.printStackTrace();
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
			value = (Object)super.get(key);
		}catch(Exception e) {
			e.printStackTrace();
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
		Object obj = super.get(key);
		if(obj instanceof List){
			return (List<String>)obj;
		}
		List<String> al = new ArrayList<String>();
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
			e.printStackTrace();
			logger.error(e.getMessage());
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
		Iterator<String> it = keySet().iterator();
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
		Iterator<String> it = this.keySet().iterator();
		while(it.hasNext()){
			String key = it.next();
			if( key.startsWith(s) ){
				result.put(key, this.getString(key));
			}
		}
		return result;
	}

	
	/**
	 * 입력받은 key값을 Camel표기법으로 변경하여 저장
	 */
	@Override
	public Object put(String key, Object value) {
		return super.put(key, value);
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
		super.put(key, as);
	}
	
	/**
	 * 입력받은 key와 value를 저장
	 * @param key
	 * @param value
	 */
	public void putObject(String key, Object value) {
		super.put(key, value);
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			// 암호문 형태(Base64, 4의 배수 길이)일 때만 복호화한다.
			// 평문(전화번호, 이메일 등)을 복호화하면 오히려 깨지므로 그대로 둔다.
			if (!val.equals("") && isCipherText(val)) {
				String dec = EncryptUtil.decryptHmc(val);
				if (dec != null && !dec.equals("")) {
					this.put(key, dec);
					result = true;
				}
			}
		} catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}

	/** Base64 형태의 암호문인지 판별 */
	private boolean isCipherText(String v) {
		if (v == null) return false;
		String s = v.trim();
		if (s.length() == 0 || s.length() % 4 != 0) return false;
		return s.matches("^[A-Za-z0-9+/]+={0,2}$");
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
			e.printStackTrace();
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
			e.printStackTrace();
			logger.error(e.getMessage());
		}
		return result;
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
	 * DMap 객체 전체 출력
	 */
	@SuppressWarnings("unchecked")
	@Override
	public String toString() {
		
		return super.toString();
	}

}
