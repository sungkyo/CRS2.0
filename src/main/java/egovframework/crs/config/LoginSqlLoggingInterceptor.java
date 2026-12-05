package egovframework.crs.config;

import java.lang.reflect.Method;
import java.util.Collection;
import java.util.Map;
import java.util.Properties;

import org.apache.ibatis.executor.Executor;
import org.apache.ibatis.mapping.BoundSql;
import org.apache.ibatis.mapping.MappedStatement;
import org.apache.ibatis.mapping.ParameterMapping;
import org.apache.ibatis.plugin.Interceptor;
import org.apache.ibatis.plugin.Intercepts;
import org.apache.ibatis.plugin.Invocation;
import org.apache.ibatis.plugin.Plugin;
import org.apache.ibatis.plugin.Signature;
import org.apache.ibatis.reflection.MetaObject;
import org.apache.ibatis.session.Configuration;
import org.apache.ibatis.session.ResultHandler;
import org.apache.ibatis.session.RowBounds;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * [CRS2.0] 로그인 시 실행되는 SQL 을 WAS 로그(log/server.log)에 남긴다.
 *
 * 레거시(MyBatis 매퍼/스프링 XML)는 수정하지 않고,
 * 기동 시 SqlSessionFactory 의 Configuration 에 인터셉터를 동적으로 추가한다.
 * 요청 URL 이 로그인(/login.do, /re/api/login.do) 인 경우에만 기록한다.
 */
@Intercepts(@Signature(type = Executor.class, method = "query",
        args = { MappedStatement.class, Object.class, RowBounds.class, ResultHandler.class }))
public class LoginSqlLoggingInterceptor implements Interceptor {

    private static final Logger sqlLog = LoggerFactory.getLogger("CRS.SQL.LOGIN");

    @Override
    public Object intercept(Invocation invocation) throws Throwable {
        String uri = currentUri();
        boolean isLogin = uri != null
                && (uri.endsWith("/login.do") || uri.endsWith("/re/api/login.do"));

        if (!isLogin) {
            return invocation.proceed();
        }

        Object[] args = invocation.getArgs();
        MappedStatement ms = (MappedStatement) args[0];
        Object parameter = args.length > 1 ? args[1] : null;

        BoundSql boundSql = null;
        try {
            boundSql = ms.getBoundSql(parameter);
        } catch (Exception e) {
            // 파라미터 바인딩 실패는 로깅에만 영향
        }

        long started = System.currentTimeMillis();
        try {
            Object result = invocation.proceed();
            long elapsed = System.currentTimeMillis() - started;

            if (sqlLog.isInfoEnabled()) {
                String sql = boundSql == null ? "(sql unavailable)" : oneLine(boundSql.getSql());
                String params = boundSql == null ? "[]" : bindValues(ms.getConfiguration(), boundSql, parameter);
                String count = result instanceof Collection ? String.valueOf(((Collection<?>) result).size())
                        : (result == null ? "0" : "1");
                sqlLog.info("[LOGIN SQL] {} | params={} | rows={} | {}ms | uri={}",
                        ms.getId(), params, count, elapsed, uri);
                sqlLog.info("[LOGIN SQL] {}", sql);
            }
            return result;
        } catch (Throwable t) {
            long elapsed = System.currentTimeMillis() - started;
            if (sqlLog.isInfoEnabled()) {
                String sql = boundSql == null ? "(sql unavailable)" : oneLine(boundSql.getSql());
                sqlLog.info("[LOGIN SQL][FAIL] {} | {} | uri={} | {}ms", ms.getId(), sql, uri, elapsed);
            }
            throw t;
        }
    }

    /** 기동 시 Configuration 에 동적으로 등록하기 위한 헬퍼 */
    public static void register(Configuration configuration) {
        if (configuration == null) {
            return;
        }
        configuration.addInterceptor(new LoginSqlLoggingInterceptor());
    }

    private static String currentUri() {
        try {
            Object attrs = RequestContextHolder.getRequestAttributes();
            if (attrs instanceof ServletRequestAttributes) {
                return ((ServletRequestAttributes) attrs).getRequest().getRequestURI();
            }
        } catch (Exception e) {
            // 요청 컨텍스트 없음
        }
        return null;
    }

    private static String oneLine(String sql) {
        return sql == null ? "" : sql.replaceAll("\\s+", " ").trim();
    }

    private static String bindValues(Configuration configuration, BoundSql boundSql, Object parameterObject) {
        StringBuilder sb = new StringBuilder("[");
        try {
            java.util.List<ParameterMapping> mappings = boundSql.getParameterMappings();
            MetaObject metaObject = parameterObject == null ? null : configuration.newMetaObject(parameterObject);
            for (int i = 0; i < mappings.size(); i++) {
                ParameterMapping mapping = mappings.get(i);
                Object value;
                if (boundSql.hasAdditionalParameter(mapping.getProperty())) {
                    value = boundSql.getAdditionalParameter(mapping.getProperty());
                } else if (metaObject != null && metaObject.hasGetter(mapping.getProperty())) {
                    value = metaObject.getValue(mapping.getProperty());
                } else if (parameterObject instanceof Map) {
                    value = ((Map<?, ?>) parameterObject).get(mapping.getProperty());
                } else {
                    value = null;
                }
                if (i > 0) {
                    sb.append(", ");
                }
                sb.append(mapping.getProperty()).append('=').append(mask(mapping.getProperty(), value));
            }
        } catch (Exception e) {
            sb.append("(bind error)");
        }
        return sb.append(']').toString();
    }

    /** 비밀번호는 마스킹 */
    private static Object mask(String property, Object value) {
        if (property == null) {
            return value;
        }
        String p = property.toLowerCase();
        if (p.contains("pwd") || p.contains("password")) {
            return "****";
        }
        return value;
    }

    @Override
    public Object plugin(Object target) {
        return Plugin.wrap(target, this);
    }

    @Override
    public void setProperties(Properties properties) {
        // 사용하지 않음
    }

    @SuppressWarnings("unused")
    private static Method dummy() {
        return null;
    }
}
