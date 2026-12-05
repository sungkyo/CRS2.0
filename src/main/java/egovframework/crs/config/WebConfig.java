package egovframework.crs.config;

import egovframework.ionsoft.co.kr.cmm.interceptor.AuthenticInterceptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import javax.servlet.Filter;
import javax.servlet.http.HttpServletResponse;
import java.util.HashSet;
import java.util.Set;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Autowired
    private AuthenticInterceptor authenticInterceptor;

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        Set<String> permittedURL = new HashSet<>();
        permittedURL.add("/login_page.do");
        permittedURL.add("/login.do");
        permittedURL.add("/logout.do");
        permittedURL.add("/re_login.do");
        permittedURL.add("/re/api/session.do");
        permittedURL.add("/re/api/login.do");
        permittedURL.add("/re/api/logout.do");
        permittedURL.add("/utl/web/imageSrc.do");
        
        authenticInterceptor.setPermittedURL(permittedURL);

        registry.addInterceptor(authenticInterceptor)
                .addPathPatterns("/**/*.do")
                .excludePathPatterns(
                    "/login_page.do", "/login.do", "/logout.do",
                    "/re_login.do",
                    "/re/api/session.do", "/re/api/login.do", "/re/api/logout.do",
                    "/re_assets/**",
                    "/css/**", "/images/**", "/script/**"
                );
    }

    /**
     * [CRS2.0] React 빌드 산출물(/re_assets/*)은 브라우저 캐시를 막는다.
     * 캐시가 남아 있으면 이전 번들이 계속 실행되어 화면이 갱신되지 않는다.
     */
    @Bean
    public FilterRegistrationBean<Filter> reAssetsNoCacheFilter() {
        FilterRegistrationBean<Filter> registration = new FilterRegistrationBean<Filter>();
        registration.setFilter((request, response, chain) -> {
            if (response instanceof HttpServletResponse) {
                HttpServletResponse res = (HttpServletResponse) response;
                res.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
                res.setHeader("Pragma", "no-cache");
                res.setHeader("Expires", "0");
            }
            chain.doFilter(request, response);
        });
        registration.addUrlPatterns("/re_assets/*");
        registration.setName("reAssetsNoCacheFilter");
        registration.setOrder(1);
        return registration;
    }
}
