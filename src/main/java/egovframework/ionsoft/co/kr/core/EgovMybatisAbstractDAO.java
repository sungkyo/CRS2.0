package egovframework.ionsoft.co.kr.core;

import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Hashtable;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang3.time.DateFormatUtils;
import org.apache.ibatis.exceptions.TooManyResultsException;
import org.apache.ibatis.mapping.BoundSql;
import org.apache.ibatis.mapping.ParameterMapping;
import org.apache.log4j.Logger;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.system.service.CustLogVO;

public class EgovMybatisAbstractDAO {
	protected Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private SqlSessionTemplate sqlSession;
	
	public List selectList(String statement) throws Exception {
		return selectList(statement, false);
	}
	
	public List selectList(String statement, boolean logging) throws Exception {
		return selectList(statement, null, false, null);
	}
	
	/**
	 * 쿼리 및 조회 개수를 저장안하는 목록 조회
	 * @param 
	 * @return List
	 */
	public List selectList(String statement, Object parameter) throws Exception {
		return selectList(statement, parameter, false, null);
	}
	
	/**
	 * 쿼리 및 조회 개수를 저장하는 목록 조회
	 * @param 
	 * @return List
	 */
	public List selectList(String statement, Object parameter, boolean logging, CustLogVO custLogVO) throws Exception {
		
		/**Rmap 형태의 인자 전달의 경우 HashTable 형태로 변경 2017.10.26*/
		parameter = convertRMap(parameter);
		
		
		// debug 활성화된 경우 stack trace 출력
		if (log.isDebugEnabled() == true) {
			log.debug(getStackTrace(new Exception()));
			
			BoundSql boundSql = sqlSession.getConfiguration().getMappedStatement(statement).getBoundSql(parameter);
			String query = boundSql.getSql();
			String paramLog = getParameter(parameter, boundSql);
			
			if (parameter != null) {
				if (parameter instanceof Integer || parameter instanceof Long || parameter instanceof Float || parameter instanceof Double) {
					
					query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", parameter.toString(), 0));
				} else if (parameter instanceof String) {
					
					query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", parameter.toString(), 0));
				} else if (	parameter instanceof Map ||parameter instanceof Hashtable || parameter instanceof HashMap) {

					
				} else {
					
					
					List<ParameterMapping> paramMapping = boundSql.getParameterMappings();
					Class<? extends Object> paramClass = parameter.getClass();
					int i = 0;
					for (ParameterMapping mapping: paramMapping) {
						String property = mapping.getProperty();
						Field field = null;
						
						try {
							field = paramClass.getDeclaredField(property);
							field.setAccessible(true);
						} catch (Exception e) {
							field = paramClass.getSuperclass().getDeclaredField(property);
							field.setAccessible(true);
						}
						Class<?> javaType = mapping.getJavaType();
						if (String.class == javaType) {
							query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", field.get(parameter), i));
						} else {
							query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", field.get(parameter).toString(), i));
						}
						i++;
					}
				}
			}
			
			log.debug(String.format("%n%s%nParams:%s", query, paramLog));
		}
		
		
		//쿼리조회
		List list = sqlSession.selectList(statement, parameter);
		
		//로깅처리
		if (logging == true) {
			BoundSql boundSql = sqlSession.getConfiguration().getMappedStatement(statement).getBoundSql(parameter);
			String query = boundSql.getSql();
			
			if (custLogVO == null) {
				throw new Exception("custLogVO is null.");
			}
			
			String paramLog = getParameter(parameter, boundSql);
			
			int count = 0;
			if (list != null) count = list.size();
			custLogVO.setQueryTxt(query);
			custLogVO.setQueryParam(EncryptUtil.encryptHmc(paramLog));
			custLogVO.setRecordCnt(count);
			custLogVO.setCustDtlDtti(DateFormatUtils.format(System.currentTimeMillis(), "yyyyMMdd HHmmssSSS"));
			sqlSession.selectOne("system.selectCustLogMax");
			try {
				sqlSession.insert("system.insertCustLog", custLogVO);
			} catch (Exception e) {
				log.debug(e.toString());
			}
		}
		
		//예외처리
		if (list == null || list.size() == 0){
			return new ArrayList();
		}
		
		
		if((list.get(0)) instanceof Map || (list.get(0)) instanceof HashMap){
			//Map 형태의 경우 DMap으로 처리한다.
			list = convertDMapArr(list);
		}else{
			
			for (int i=0; i<list.size(); i++) {
				if (list.get(i) == null) continue;
				
				Class<?> clazz = list.get(i).getClass();
				if (clazz == String.class || clazz.isPrimitive()) continue;
				for (Field field : clazz.getDeclaredFields()){
					field.setAccessible(true);
					if (field.get(list.get(i)) != null && field.get(list.get(i)).getClass() == String.class) {
						String value = (String)field.get(list.get(i));
						if (value != null) {
							field.set(list.get(i), value.replaceAll("&amp;", "&"));
						}
					}
				}
			}
		}
		
		return list;
	}
	
	/**
	 * 쿼리 및 조회 개수를 저장하는 조회
	 * @param 
	 * @return Object
	 */
	public <T> T selectOne(String statement, Object parameter) throws Exception {
		return selectOne(statement, parameter, false, null);
	}
	
	/**
	 * 쿼리 및 조회 개수를 저장안하는 조회
	 * @param 
	 * @return Object
	 */
	public <T> T selectOne(String statement, Object parameter, boolean logging, CustLogVO custLogVO) throws Exception {

		/**Rmap 형태의 인자 전달의 경우 HashTable 형태로 변경 2017.10.26*/
		parameter = convertRMap(parameter);
		
		
		// debug 활성화된 경우 stack trace 출력
		if (log.isDebugEnabled() == true) {
			log.debug(getStackTrace(new Exception()));
			
			BoundSql boundSql = sqlSession.getConfiguration().getMappedStatement(statement).getBoundSql(parameter);
			String query = boundSql.getSql();
			String paramLog = getParameter(parameter, boundSql);
			
			if (parameter != null) {
				if (parameter instanceof Integer || parameter instanceof Long || parameter instanceof Float || parameter instanceof Double) {
					
					query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", parameter.toString(), 0));
				} else if (parameter instanceof String) {
					
					query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", parameter.toString(), 0));
				} else if (	parameter instanceof Map ||parameter instanceof Hashtable || parameter instanceof HashMap) {
					
					
				} else {
					
					List<ParameterMapping> paramMapping = boundSql.getParameterMappings();
					Class<? extends Object> paramClass = parameter.getClass();
					int i = 0;
					for (ParameterMapping mapping: paramMapping) {
						String property = mapping.getProperty();
						Field field = null;
						
						try {
							field = paramClass.getDeclaredField(property);
							field.setAccessible(true);
						} catch (Exception e) {
							field = paramClass.getSuperclass().getDeclaredField(property);
							field.setAccessible(true);
						}
						Class<?> javaType = mapping.getJavaType();
						if (String.class == javaType) {
							query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", field.get(parameter), i));
						} else {
							query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", field.get(parameter).toString(), i));
						}
						i++;
					}
				}
			}
			
			log.debug(String.format("%n%s%nParams:%s", query, paramLog));
		}
		
		List<T> list = sqlSession.selectList(statement, parameter);
		
		if (logging == true) {
			BoundSql boundSql = sqlSession.getConfiguration().getMappedStatement(statement).getBoundSql(parameter);
			String query = boundSql.getSql();
			
			if (custLogVO == null) {
				throw new Exception("custLogVO is null.");
			}
			
			String paramLog = getParameter(parameter, boundSql);
			
			int count = 0;
			if (list != null) count = 1;
			custLogVO.setQueryTxt(query);
			custLogVO.setQueryParam(EncryptUtil.encryptHmc(paramLog));
			custLogVO.setRecordCnt(count);
			custLogVO.setCustDtlDtti(DateFormatUtils.format(System.currentTimeMillis(), "yyyyMMdd HHmmssSSS"));
			sqlSession.selectOne("system.selectCustLogMax");
			sqlSession.insert("system.insertCustLog", custLogVO);
		}
		
		if (list == null || list.size() == 0) return null;
		if (list.size() > 1) {
			throw new TooManyResultsException("Expected one result (or null) to be returned by selectOne(), but found: " + list.size());
		}
		
		if((list.get(0)) instanceof Map || (list.get(0)) instanceof HashMap){
			//Map 형태의 경우 DMap으로 처리한다.
			list = convertDMapArr(list);
		}else{
			
			for (int i=0; i<list.size(); i++) {
				if (list.get(i) == null) continue;
				
				Class<?> clazz = list.get(i).getClass();
				if (clazz == String.class || clazz.isPrimitive()) continue;
				for (Field field : clazz.getDeclaredFields()){
					field.setAccessible(true);
					if (field.get(list.get(i)) != null && field.get(list.get(i)).getClass() == String.class) {
						String value = (String)field.get(list.get(i));
						if (value != null) {
							field.set(list.get(i), value.replaceAll("&amp;", "&"));
						}
					}
				}
			}
		}
		
		return list.get(0);
	}
	
	/**
	 * 파라미터 값 조회
	 * @param 
	 * @return String
	 */
	public String getParameter(Object parameter, BoundSql boundSql) {
		Object paramObj = parameter;
		StringBuilder paramLog = new StringBuilder();
		if (paramObj != null) {
			if (paramObj instanceof String) {
				paramLog.append("'" + paramObj + "'");
			} else if (paramObj instanceof Integer || paramObj instanceof Long || paramObj instanceof Float || paramObj instanceof Double) {
				paramLog.append(paramObj);
			} else if (paramObj instanceof Map) {
				paramLog.append(paramObj);
			} else {
				List<ParameterMapping> mappings = boundSql.getParameterMappings();
				Class<? extends Object>paramClass = paramObj.getClass();
				for (ParameterMapping mapping: mappings) {
					String property = mapping.getProperty();
					String value = null;
					try {
						Field field = null;
						try {
							field = paramClass.getDeclaredField(property);
							field.setAccessible(true);
							value = field.get(paramObj).toString();
						} catch (Exception e) {
							field = paramClass.getSuperclass().getDeclaredField(property);
							field.setAccessible(true);
							value = field.get(paramObj).toString();
						}
					} catch (Exception e) {
						e.printStackTrace();
					}
					
					if (paramLog.length() > 0) {
						paramLog.append(",");
					}
					paramLog.append(property + "=" + value);
				}
			}
		}
		
		return paramLog.toString();
	}
	
	public int insert(String statement) {
		return insert(statement, null);
	}
	
	public int insert(String statement, Object parameter) {

		/**Rmap 형태의 인자 전달의 경우 HashTable 형태로 변경 2017.10.26*/
		parameter = convertRMap(parameter);
		
		
		
		// debug 활성화된 경우 stack trace 출력
		if (log.isDebugEnabled() == true) {
			log.debug(getStackTrace(new Exception()));
			
			BoundSql boundSql = sqlSession.getConfiguration().getMappedStatement(statement).getBoundSql(parameter);
			String query = boundSql.getSql();
			String paramLog = getParameter(parameter, boundSql);
			
			if (parameter != null) {
				if (parameter instanceof Integer || parameter instanceof Long || parameter instanceof Float || parameter instanceof Double) {
					query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", parameter.toString(), 0));
				} else if (parameter instanceof String) {
					query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", parameter.toString(), 0));
				} else if (parameter instanceof Map) {
					
				} else {
					List<ParameterMapping> paramMapping = boundSql.getParameterMappings();
					Class<? extends Object> paramClass = parameter.getClass();
					int i = 0;
					for (ParameterMapping mapping: paramMapping) {
						String property = mapping.getProperty();
						Field field = null;
						
						try {
							field = paramClass.getDeclaredField(property);
							field.setAccessible(true);
//							value = field.get(paramObj).toString();
							Class<?> javaType = mapping.getJavaType();
							if (String.class == javaType) {
								query = query.replaceFirst("\\?", String.format("'%s' /*p(%d)*/", field.get(parameter), i));
							} else {
								query = query.replaceFirst("\\?", String.format("%s /*p(%d)*/", field.get(parameter).toString(), i));
							}
						} catch (Exception e) {
							try {
								field = paramClass.getSuperclass().getDeclaredField(property);
								field.setAccessible(true);
							} catch (Exception e1) {
								e1.printStackTrace();
							}
//							value = field.get(paramObj).toString();
						}
						i++;
					}
				}
			}
			
			log.debug(String.format("%n%s%nParams:%s", query, paramLog));
		}
		return sqlSession.insert(statement, parameter);
	}
	
	public int update(String statement) {
		return update(statement, null);
	}
	
	public int update(String statement, Object parameter) {

		/**Rmap 형태의 인자 전달의 경우 HashTable 형태로 변경 2017.10.26*/
		parameter = convertRMap(parameter);
		
		
		// debug 활성화된 경우 stack trace 출력
		if (log.isDebugEnabled() == true) {
			log.debug(getStackTrace(new Exception()));
		}
		return sqlSession.update(statement, parameter);
	}
	
	public int delete(String statement) {
		return delete(statement, null);
	}
	
	public int delete(String statement, Object parameter) {

		/**Rmap 형태의 인자 전달의 경우 HashTable 형태로 변경 2017.10.26*/
		parameter = convertRMap(parameter);
		
		
		// debug 활성화된 경우 stack trace 출력
		if (log.isDebugEnabled() == true) {
			log.debug(getStackTrace(new Exception()));
		}
		return sqlSession.delete(statement, parameter);
	}
	
	private String getStackTrace(Exception e) {
		String cr = StringUtils.defaultString(System.getProperty("line.seperatorChar"), "\n");
		StringBuilder result = new StringBuilder(cr + cr + "[++DAO trace info++]" + cr);
		StackTraceElement[] stes = Thread.currentThread().getStackTrace();
		if (stes != null) {
			for (int i=0; i<stes.length; i++) {
				StackTraceElement ste = stes[i];
				
//				if (StringUtils.equals(this.getClass().getName(), ste.getClassName()) == true) {
				if (StringUtils.startsWith(ste.getClassName(), "java.lang.Thread") == true || StringUtils.indexOf(ste.getClassName(), "EgovMybatisAbstractDAO") >= 0 || StringUtils.indexOf(ste.getClassName(), "egovframework.ionsoft.co.kr") < 0) {
					continue;
				}
				result.append(String.format("%s.%s(%s:%s)", ste.getClassName(), ste.getMethodName(), ste.getFileName(), ste.getLineNumber()) + cr);
			}
		}
		
		return result.toString();
	}
	
//	private String extractDirectClass(String simpleClassName) {
//		if (null == simpleClassName || "".equals(simpleClassName)) {
//			return "";
//		}
//		int lastSign = simpleClassName.lastIndexOf("$");
//		if (lastSign < 0) {
//			return simpleClassName;
//		}
//		return simpleClassName.substring(0, lastSign);
//	}
	
	/**
	 * RMap형태로 파라미터가 전달되면 HashTable 객체를 반환
	 * @param parameter
	 * @return
	 */
	@SuppressWarnings({ "unchecked", "unused" })
	private Object convertRMap(Object parameter){
		Object result = parameter; 
		if(parameter != null){
			if(parameter instanceof RMap){
				result = ((RMap) parameter).getParam();
			}
		}
		return result;
	}
	

	
	
	/**
	 * Map형태의 ArrayList라면 DMap 형태로 변환
	 * @param hm
	 * @return
	 */
	@SuppressWarnings({ "unchecked", "unused" })
	private <E> List<E> convertDMapArr(Object arg1){
		Object result = arg1; 
		if(arg1 != null){
			if(arg1 instanceof List || arg1 instanceof ArrayList){
				ArrayList dlist = new ArrayList();
				ArrayList list = (ArrayList) arg1;
				for(Object obj : list){
					dlist.add(this.convertDMap(obj));
				}
				result = dlist;
			}
		}
		return (List<E>) result;
	}
	
	/**
	 * Map형태의 결과라면 DMap 으로 변환
	 * @param hm
	 * @return
	 */
	@SuppressWarnings("unchecked")
	private <T> T convertDMap(Object arg1){
		Object result = arg1; 
		if(arg1 instanceof Map || arg1 instanceof HashMap){
			
			Map<String, ?> map = (Map<String, ?>) arg1;
			if(map != null){
				DMap dmap = new DMap();
				String key = null;
				Object obj = null;
				Iterator<String> iter = map.keySet().iterator();
				while(iter.hasNext()){
					key = (String) iter.next();
					obj = map.get(key);
					dmap.put(key.toLowerCase(), obj.toString().trim());
				}
				result = dmap;
				//logger.debug(dmap.toString());
			}
		}
		return (T) result;
	}
}
