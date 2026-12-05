package egovframework.crs.config;

import javax.annotation.PostConstruct;
import javax.sql.DataSource;

import org.apache.ibatis.session.SqlSessionFactory;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;

/**
 * [CRS2.0] 기동 시 로그인 SQL 로깅 인터셉터를 MyBatis Configuration 에 등록한다.
 *
 * 레거시 context-mapper.xml / mybatis-config.xml 을 수정하지 않기 위해
 * 런타임에 SqlSessionFactory 의 Configuration 에 addInterceptor 로 추가한다.
 */
@Configuration
public class SqlLoggingConfig {

    @Autowired(required = false)
    private SqlSessionTemplate sqlSessionTemplate;

    @Autowired(required = false)
    private SqlSessionFactory sqlSessionFactory;

    @Autowired(required = false)
    private DataSource dataSource;

    @PostConstruct
    public void registerLoginSqlLogging() {
        try {
            if (sqlSessionFactory != null) {
                LoginSqlLoggingInterceptor.register(sqlSessionFactory.getConfiguration());
                return;
            }
            if (sqlSessionTemplate != null) {
                LoginSqlLoggingInterceptor.register(sqlSessionTemplate.getConfiguration());
            }
        } catch (Exception e) {
            // 로깅 등록 실패가 기동을 막지 않도록 한다
            System.err.println("[CRS2.0] 로그인 SQL 로깅 등록 실패: " + e.getMessage());
        }
    }
}
