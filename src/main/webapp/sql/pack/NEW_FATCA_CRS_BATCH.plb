CREATE OR REPLACE PACKAGE BODY CRS.NEW_FATCA_CRS_BATCH
IS

    PROCEDURE CREATE_BATCH_LOG(  in_rpt_ym               IN  VARCHAR2
                               , in_rpt_trty_dscd               IN  VARCHAR2
                               , in_btch_prgm_id         IN  VARCHAR2   
                               , in_sno                  IN  NUMBER DEFAULT NULL                          
                               , in_btch_prgm_nm         IN  VARCHAR2
                               , in_btch_prgm_step       IN  VARCHAR2
                               , in_btch_step_nm         IN  VARCHAR2
                               , in_btch_cnt             IN  VARCHAR2
                               , in_stts_cod             IN  VARCHAR2
                               , in_strt_dtm             IN  VARCHAR2
                               , in_end_dtm              IN  VARCHAR2
                               , in_rmks                 IN  VARCHAR2
                              ) IS
    
    /******************************************************************************
    NAME     : CREATE_BATCH_LOG
    PURPOSE  : 배치로그
    REVISIONS:
    Ver        Date        Author           Description
    ---------  ----------  ---------------  ------------------------------------
    1.0        2017-12-11                   1. Created this procedure.
    
    NOTES:
    ******************************************************************************/
    v_cnt                                               NUMBER;
    
    BEGIN

        SELECT COUNT(0)
             INTO
               v_cnt
        FROM CRS.TB_SYS_BTCH_LOG A1
        WHERE A1.RPT_YM = in_rpt_ym
          AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd          
	  AND A1.BTCH_PRGM_ID = in_btch_prgm_id
          AND SNO = in_sno
        ;
        

           
        INSERT INTO CRS.TB_SYS_BTCH_LOG NOLOGGING (  RPT_YM
                                                   , RPT_TRTY_DSCD
                                                   , BTCH_PRGM_ID
                                                   , SNO
                                                   , BTCH_PRGM_NM
                                                   , BTCH_PRGM_STEP
                                                   , BTCH_STEP_NM
                                                   , BTCH_CNT
                                                   , STTS_COD
                                                   , STRT_DTM
                                                   , END_DTM
                                                   , RMKS
                                                   , LAS_ALTR_DTM
                                                   ) VALUES ( in_rpt_ym
                                                            , in_rpt_trty_dscd
                                                            , in_btch_prgm_id
                                                            , in_sno
                                                            , in_btch_prgm_nm
                                                            , in_btch_prgm_step
                                                            , in_btch_step_nm
                                                            , in_btch_cnt
                                                            , in_stts_cod
                                                            , in_strt_dtm
                                                            , in_end_dtm
                                                            , in_rmks
                                                            , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                            );
                           
        
        
        COMMIT;

    EXCEPTION 
      WHEN OTHERS THEN
          ROLLBACK;
          
    END;

    PROCEDURE CREATE_SYS_EMP( in_rpt_ym         IN VARCHAR2
                            , in_rpt_trty_dscd   IN VARCHAR2
			    , in_input_dscd                IN VARCHAR2
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                            ) IS
    
        /******************************************************************************
        NAME     : CREATE_SYS_EMP
        PURPOSE  : 현대차증권 임직원정보 생성
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2017-12-26                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                        
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        
        
        CURSOR cur_sys_emp IS        
            --영업직원(지점장 포함)
            SELECT C.MANG_EMP                                                 AS EMP_NO
                 , A.KR_NM                                                    AS KR_NM  
                 , B.DPT_CD                                                   AS DPT_CD
                 , CASE WHEN A.EMP_STAT = '0' THEN '00' --재직
                        WHEN A.EMP_STAT = '1' THEN '10' --휴직  
                        WHEN A.EMP_STAT = '9' THEN '20' --퇴직  
                        ELSE '99' --기타
                   END                                                        AS EMP_STAT
                 , A.HP                                                       AS HDP_NO
                 , A.EMAIL_ADR                                                AS EMAIL       
                 , 'STF_CM'                                                   AS AUTHR_CD
                 , NVL(A.OFCE_TEL,B.TEL_NO) AS TEL_NO
            FROM SHS.EA001M00 A
               , SHS.CZ035C00 B
               , (SELECT  MANG_EMP
                  FROM  SHS.BA003M00
                  GROUP BY MANG_EMP
                 ) C 
            WHERE A.EMP_NO = C.MANG_EMP   
              AND A.BEL_BR = B.DPT_CD
              AND A.BEL_BR <> '926'   -- 스마트금융센터 제외   
              AND A.BEL_BR <> '980'   -- 컴플라이언스팀 제외
              -- AND A.BEL_BR <> '969' --개발에만 필요함
              -- AND A.EMP_NO LIKE '0%'
              AND SUBSTR(A.EMP_NO,0,2) < '70'
              AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직
              AND A.EMP_TP01 NOT IN ('0040','0050') --사무전담,계약
              AND A.EMP_NO <> '0600511' --개발에만
            UNION ALL
            --CS
            SELECT A.EMP_NO 
                 , A.KR_NM 
                 , B.DPT_CD
                 , CASE WHEN EMP_STAT = '0' THEN '00' --재직
                        WHEN EMP_STAT = '1' THEN '10' --휴직  
                        WHEN EMP_STAT = '9' THEN '20' --퇴직  
                        ELSE '99' --기타
                   END                                                        AS EMP_STAT
                 , HP                                                         AS HDP_NO
                 , A.EMAIL_ADR EMAIL
                 , CASE WHEN C.USER_GRP = '0120' THEN 'MNG_BR' --CS팀장
                        ELSE 'STF_BR'-- CS직원
                   END                                                        AS AUTHR_CD
                 , NVL(A.OFCE_TEL,B.TEL_NO)                                   AS TEL_NO
            FROM SHS.EA001M00 A
               , SHS.CZ035C00 B
               , SHS.CA310M00 C
            WHERE A.BEL_BR = B.DPT_CD             
              AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직
              AND A.EMP_TP01 IN ('0040','0050') --사무전담,계약
              AND A.EMP_NO = C.USER_ID(+)
              AND NVL(B.DPT_TP,'1') ='1'
            UNION ALL
            -- 컴플직원은 항상 보고 담당자 
            SELECT A.EMP_NO 
                 , A.KR_NM 
                 , B.DPT_CD
                 , CASE WHEN EMP_STAT = '0' THEN '00' --재직
                        WHEN EMP_STAT = '1' THEN '10' --휴직  
                        WHEN EMP_STAT = '9' THEN '20' --퇴직  
                        ELSE '99' --기타
                   END                                                        AS EMP_STAT
                 , HP                                                         AS HDP_NO
                 , A.EMAIL_ADR                                                AS EMAIL
                 , 'STF_RP'                                                   AS AUTHR_CD
                 , NVL(A.OFCE_TEL,B.TEL_NO)                                   AS TEL_NO
            FROM SHS.EA001M00 A
               , SHS.CZ035C00 B
            WHERE A.BEL_BR = '980' 
              --AND A.EMP_NO LIKE '0%'
              AND SUBSTR(A.EMP_NO,0,2) < '70'
              AND A.BEL_BR = B.DPT_CD 
              AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직    
              AND A.EMP_NO NOT IN (SELECT  EMP_NO 
                                   FROM  TB_COAM_USERAUTHR
                                   WHERE AUTHR_CD = 'MNG_RP'
                                   )
            UNION ALL
            --스마트금융센터와 영업추진팀,결제업무팀  직원은 지점CS 담당자
            SELECT A.EMP_NO 
                 , A.KR_NM 
                 , B.DPT_CD
                 , CASE WHEN EMP_STAT = '0' THEN '00' --재직
                        WHEN EMP_STAT = '1' THEN '10' --휴직  
                        WHEN EMP_STAT = '9' THEN '20' --퇴직  
                        ELSE '99' --기타
                   END                                                        AS EMP_STAT
                 , HP                                                         AS HDP_NO
                 , A.EMAIL_ADR                                                AS EMAIL
                 , 'STF_BR'                                                   AS AUTHR_CD
                 , NVL(A.OFCE_TEL,B.TEL_NO)                                   AS TEL_NO
            FROM SHS.EA001M00 A
               , SHS.CZ035C00 B
            WHERE A.BEL_BR IN ('926','966','939') 
              --AND A.EMP_NO LIKE '0%'
              AND SUBSTR(A.EMP_NO,0,2) < '70'
              AND A.BEL_BR = B.DPT_CD 
              AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직    
            ORDER BY DPT_CD 
            ;

        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_SYS_EMP';
            v_btch_prgm_nm:= '임직원정보 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
	    out_msg    := ' ';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';

            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;

            IF TRIM(in_rpt_trty_dscd) != '01' THEN
                v_stts_cod := '14';
                v_rmks    := '임직원정보 생성은 FATCA로 실행 해주세요.';
                RAISE define_user_error;
            END IF;

            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            
            
            
            /*-------------------------------------------------------------------------------------------------------------
            * [임직원정보 삭제 시작'
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
	    v_btch_step_nm := '[임직원정보 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	    DELETE FROM CRS.TB_COAM_USER
            WHERE EMP_NO IN (SELECT A.EMP_NO
                             FROM CRS.TB_COAM_USER A
                                , CRS.TB_COAM_USERAUTHR B
                             WHERE A.DEPT_CD <> '969'
                               AND A.EMP_NO = B.EMP_NO
                               AND B.AUTHR_CD NOT IN ('MNG_RP')                       
                             MINUS
                             (SELECT  C.MANG_EMP EMP_NO                 
                              FROM SHS.EA001M00 A
                                 , CZ035C00 B
                                 , (SELECT  MANG_EMP
                                    FROM  BA003M00
                                    GROUP BY MANG_EMP
                                   ) C 
                              WHERE A.EMP_NO = C.MANG_EMP   
                                AND  A.BEL_BR = B.DPT_CD
                                AND  A.BEL_BR <> '926'      
                                --AND  A.EMP_NO LIKE '0%'
                                AND  SUBSTR(A.EMP_NO,0,2) < '70'     
                                AND  A.EMP_STAT IN ( '0','1') -- 재직중, 휴직
                                AND  A.EMP_TP01 NOT IN ('0040','0050') --사무전담,계약
                              UNION ALL
                              --CS
                              SELECT A.EMP_NO         
                              FROM SHS.EA001M00 A
                                 , CZ035C00 B
                              WHERE A.BEL_BR = B.DPT_CD 
                                AND  A.EMP_STAT IN ( '0','1') -- 재직중, 휴직
                                AND  A.EMP_TP01 IN ('0040','0050') --사무전담,계약
                                AND  NVL(B.DPT_TP,'1') ='1'                              
                              UNION ALL
                              -- 컴플라이언스팀
                              SELECT A.EMP_NO 
                              FROM SHS.EA001M00 A
                                 , CZ035C00 B
                              WHERE  A.BEL_BR = '980' 
                                -- AND  A.EMP_NO LIKE '0%'
                                AND  SUBSTR(A.EMP_NO,0,2) < '70'     
                                AND  A.BEL_BR = B.DPT_CD 
                                AND  A.EMP_STAT IN ( '0','1') -- 재직중, 휴직    
                              UNION ALL
                              --스마트금융센터와 영업추진팀,결제업무팀
                              SELECT A.EMP_NO                         
                              FROM SHS.EA001M00 A
                                 , CZ035C00 B
                              WHERE  A.BEL_BR IN ('926','966','939')
                                -- AND  A.EMP_NO LIKE '0%'
                                AND  SUBSTR(A.EMP_NO,0,2) < '70'     
                                AND  A.BEL_BR = B.DPT_CD 
                                AND  A.EMP_STAT IN ( '0','1') -- 재직중, 휴직    
                             )
                        );
            
	    v_btch_cnt  := v_btch_cnt +NVL(SQL%ROWCOUNT,0);
	    
	    COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[임직원정보 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.03';
            v_btch_step_nm := '[임직원정보 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            /*-------------------------------------------------------------------------------------------------------------
            *[임직원정보 생성 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.04';
	    v_btch_step_nm := '[임직원정보 생성 시작]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            FOR v_sys_emp IN cur_sys_emp LOOP

		MERGE INTO CRS.TB_COAM_USER A   
                USING DUAL
                ON ( A.EMP_NO = v_sys_emp.EMP_NO )
                WHEN MATCHED THEN
                    UPDATE SET
                          A.EMP_NM     = v_sys_emp.KR_NM
                        , A.DEPT_CD    = v_sys_emp.DPT_CD
                        , A.BRCH_CD    = v_sys_emp.DPT_CD
                        , A.EMP_STAT   = v_sys_emp.EMP_STAT
                        , A.HDP_NO     = v_sys_emp.HDP_NO
                        , A.EMAIL      = v_sys_emp.EMAIL
                        , A.LT_ID      = 'JOB'
                        , A.LT_DT      = TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS') 
                        , A.TEL_NO     = v_sys_emp.TEL_NO 
                
                WHEN NOT MATCHED THEN
                INSERT ( EMP_NO
                       , EMP_NM
                       , DEPT_CD
                       , BRCH_CD
                       , EMP_STAT
                       , HDP_NO
                       , EMAIL
                       , FST_ID
                       , LT_ID
                       , FST_DT
                       , LT_DT
                       , TEL_NO
                       ) VALUES (v_sys_emp.EMP_NO
                                , v_sys_emp.KR_NM
                                , v_sys_emp.DPT_CD
                                , v_sys_emp.DPT_CD
                                , v_sys_emp.EMP_STAT
                                , v_sys_emp.HDP_NO
                                , v_sys_emp.EMAIL
                                , 'JOB'
                                , 'JOB'
                                , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')  
                                , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')  
                                , v_sys_emp.TEL_NO 
                                );

                MERGE INTO CRS.TB_COAM_USERAUTHR A      
                USING DUAL
                ON ( A.EMP_NO = v_sys_emp.EMP_NO )
                WHEN MATCHED THEN 
                    UPDATE SET       
                          A.AUTHR_CD   = v_sys_emp.AUTHR_CD             
                        , A.LT_ID      = 'JOB'
                        , A.LT_DT      = TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')  
                WHEN NOT MATCHED THEN
                    INSERT ( EMP_NO
                           , AUTHR_CD                     
                           , FST_ID
                           , FST_DT
                           , LT_ID                    
                           , LT_DT
                           ) VALUES ( v_sys_emp.EMP_NO
                                    , v_sys_emp.AUTHR_CD                      
                                    , 'JOB'                      
                                    , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')  
                                    , 'JOB'
                                    , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')  
                                    ); 

            v_btch_cnt  := v_btch_cnt +NVL(SQL%ROWCOUNT,0);
            
	    COMMIT;

	    END LOOP;

            /*-------------------------------------------------------------------------------------------------------------
            *[임직원정보 생성 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.05';
	    v_btch_step_nm := '[임직원정보 생성 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            


            /*-------------------------------------------------------------------------------------------------------------
            *[임직원정보 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[임직원정보 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
        EXCEPTION 
            WHEN define_user_error THEN        
            
                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	                
	    WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);              
    END;

    PROCEDURE CREATE_MAT_PRD( in_rpt_ym         IN VARCHAR2
                            , in_rpt_trty_dscd  IN VARCHAR2
                            , in_input_dscd     IN VARCHAR2
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                            ) IS
    
        /******************************************************************************
        NAME     : CREATE_MAT_PRD
        PURPOSE  : 년도별 상품분류 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2017-12-26                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                        
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        
        
        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_MAT_PRD';
            v_btch_prgm_nm:= '상품분류 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


            /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';
            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                out_msg    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            BEGIN
              SELECT A.RMND_BS_DT
                   , A.DDLG_ST_DT
                   , A.RPRT_CLSN_YN
               INTO
                     v_rmnd_bs_dt
                   , v_ddlg_st_dt
                   , v_rprt_clsn_yn
              FROM TB_GD_M_DDLG_BS A
              WHERE A.RPT_YM = in_rpt_ym
                AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
            
              EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                      v_stts_cod := '20';
                      v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
                      RAISE define_user_error;
            END;
            
            /**실사시작일자 전에 실행*/
            IF v_ddlg_st_dt <= TO_CHAR(SYSDATE, 'YYYYMMDD') THEN
                v_stts_cod := '21';
                v_rmks    := '실사시작일자 전에 실행 되어야 합니다.';
                RAISE define_user_error;
            END IF;
            
            /*-------------------------------------------------------------------------------------------------------------
            *상품분류 삭제 시작
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
	    v_btch_step_nm := '[상품분류 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM TB_GD_MAT_PRD NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
	    v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *상품분류 삭제 완료
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.03';
	    v_btch_step_nm := '[상품분류 삭제 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            
	    IF in_input_dscd = 'I' THEN
                
		/*-------------------------------------------------------------------------------------------------------------
                *[상품분류 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
	        v_btch_step_nm := '[상품분류 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
		INSERT INTO TB_GD_MAT_PRD NOLOGGING( RPT_YM
                                                   , RPT_TRTY_DSCD
                                                   , LGRTP_CD
                                                   , MIDTP_CD
                                                   , SMTP_CD
                                                   , DETL_TP_CD
                                                   , PRD_DSCD
                                                   , GD_CD
                                                   , LGRTP_NM
                                                   , MIDTP_NM
                                                   , SMTP_NM
                                                   , DETL_TP_NM
                                                   , GD_NAM
                                                   , ACT_DSCD
                                                   , RPT_YN
                                                   , PROCS_EMPNO
                                                   , PROCS_DT
                                                   , PROCS_TM
                                                   , LST_ID
                                                   , LST_DT
                                                   )SELECT in_rpt_ym                                             AS RPT_YM
                                                         , in_rpt_trty_dscd                                      AS RPT_TRTY_DSCD
                                                         , LRGTP_CD                                 
                                                         , MIDTP_CD                                 
                                                         , SMTP_CD                                 
                                                         , DETL_TP_CD                                 
                                                         , 'GDS'                                                 AS PRD_DSCD
                                                         , GD_CD                                           
                                                         , LRGTP_NM                                 
                                                         , MIDTP_NM                                 
                                                         , SMTP_NM                                 
                                                         , DETL_TP_NM                                 
                                                         , GD_NAM                                 
                                                         , ACT_DSCD
                                                         , RPT_YN                                 
                                                         , 'BATCH'                                               AS    PROCS_EMPNO
                                                         , TO_CHAR(SYSDATE, 'YYYYMMDD')                          AS    PROCS_DT
                                                         , TO_CHAR(SYSDATE, 'HH24MISS')                          AS    PROCS_TM
                                                         , 'BATCH'                                               AS    LST_ID
                                                         , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                  AS    LST_DT
                                                    FROM TB_MAT_GDS                                 
                                                    UNION ALL                                     
                                                    SELECT in_rpt_ym                                               AS RPT_YM
                                                         , in_rpt_trty_dscd                                        AS RPT_TRTY_DSCD
                                                         , LRGTP_CD                                     
                                                         , MIDTP_CD                                     
                                                         , SMTP_CD                                     
                                                         , DETL_TP_CD                                     
                                                         , 'CTS'                                                   AS PRD_DSCD
                                                         , GD_CD                                         
                                                         , LRGTP_NM                                     
                                                         , MIDTP_NM                                     
                                                         , SMTP_NM                                     
                                                         , DETL_TP_NM                                     
                                                         , NULL                                                    AS GD_NAM
                                                         , ACT_DSCD
                                                         , RPT_YN                                         
                                                         , 'BATCH'                                                 AS    PROCS_EMPNO
                                                         , TO_CHAR(SYSDATE, 'YYYYMMDD')                            AS    PROCS_DT
                                                         , TO_CHAR(SYSDATE, 'HH24MISS')                            AS    PROCS_TM
                                                         , 'BATCH'                                                 AS    LST_ID
                                                         , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                    AS    LST_DT
                                                    FROM TB_MAT_CTS;
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                
		COMMIT;
		
		/*-------------------------------------------------------------------------------------------------------------
                *[상품분류 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.05';
	        v_btch_step_nm := '[상품분류 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            END IF;            

            
            /*-------------------------------------------------------------------------------------------------------------
            *[상품분류 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[상품분류 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);    
    
    END;

    PROCEDURE CREATE_M_CUST(  in_rpt_ym          IN VARCHAR2
                            , in_rpt_trty_dscd   IN VARCHAR2
                            , in_input_dscd      IN VARCHAR2			    
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                           ) IS
        /******************************************************************************
        NAME     : CREATE_M_CUST
        PURPOSE  : 고객기본 관리 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2017-12-26                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
        					      
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
    
    
        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_M_CUST';
            v_btch_prgm_nm:= '고객기본 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
	    out_msg    := ' ';
	    
	    
	    /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';

            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;

            IF TRIM(in_rpt_trty_dscd) != '01' THEN
                v_stts_cod := '14';
                v_rmks    := '고객정보 생성은 FATCA로 실행 해주세요.';
                RAISE define_user_error;
            END IF;

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);	 
	    
            /*-------------------------------------------------------------------------------------------------------------
            * [고객기본 삭제 시작'
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
	    v_btch_step_nm := '[고객기본 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
	    
            CRS.NEW_FATCA_CRS_BATCH.TRUNCATE_TABLE('TB_GD_M_CUST');
            
            /*-------------------------------------------------------------------------------------------------------------
            *[고객기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.03';
            v_btch_step_nm := '[고객기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
          
          
	    IF in_input_dscd = 'I' THEN

                 /*-------------------------------------------------------------------------------------------------------------
                 *[고객기본 생성 시작]
                 *-------------------------------------------------------------------------------------------------------------*/
                 v_btch_prgm_step := '1.04';
	         v_btch_step_nm := '[고객기본 생성 시작]';
                 v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                 CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	         INSERT INTO TB_GD_M_CUST NOLOGGING(  CUST_NO
                                                , LST_ACC_NO
                                                , CUST_STAT
                                                , NW_PRX_YN
                                                , CUST_KND
                                                , CNTRY_CD
                                                , CNTRY_KND
                                                , CUST_NM
                                                , CUST_ENG_NM
                                                , CMPN_SCAL_CD
                                                , LST_FLG
                                                , BIRTH_DT
                                                , BZR_NO
                                                , CP_NO
                                                , JOB_CD
                                                , IDCS_TFB_CD
                                                , REG_BRCH_CD
                                                , MG_BRCH_CD
                                                , CUST_MG_EMP
                                                , TEL_NO
                                                , MBL_NO
                                                , EMAIL
                                                , HOME_POST
                                                , HOME_ADDR
                                                , HOME_DTL_ADDR
                                                , OFFICE_POST
                                                , OFFICE_ADDR
                                                , OFFICE_DTL_ADDR
                                                , ADDR_CNTRY_CD
                                                , ENG_POST
                                                , ENG_ADDR
                                                , ENG_DTL_ADDR
                                                , PROCS_EMPNO
                                                , PROCS_DT
                                                , PROCS_TM
                                                , CDD_NAT_CD
                                                , CDD_FRGN_ENG_NM
                                                , CDD_FRGN_ATL_ADR
                                                , CDD_REAL_POSN_NATN
                                                , CDD_REAL_POSN_KR_NM
                                                , CDD_REP_FRGNER_NATN
                                                , CDD_OFCE_NAT_CD
                                                , CDD_MAIN_NAT_CD
                                                , CDD_ABRD_RES_YN
                                                , CDD_ABRD_RES_NAT_CD
                                                , CDD_ABRD_RES_ADDR
                                              )
                                              SELECT D1.CUST_NO
                                                   , D1.LST_ACC_NO
                                                   , D1.CUST_STAT
                                                   , CASE WHEN NVL(D2.RPT_TRTY_DSCD, '01') IN ('01') THEN
                                                           CASE WHEN D1.ACC_MIN_ESTBDT <= '20140630' THEN 'N'
                                                            ELSE 'Y'
                                                           END
                                                          ELSE 
                                                           CASE WHEN D1.ACC_MIN_ESTBDT <= '20151231' THEN 'N'
                                                            ELSE 'Y'
                                                           END         
                                                     END                                                                                          AS NW_PRX_YN
                                                   , D1.CUST_KND
                                                   , D1.CNTRY_CD
                                                   , D1.CNTRY_KND
                                                   , D1.CUST_NM
                                                   , D1.CUST_ENG_NM
                                                   , D1.CMPN_SCAL_CD
                                                   , D1.LST_FLG
                                                   , D1.BIRTH_DT
                                                   , D1.BZR_NO
                                                   , D1.CP_NO
                                                   , D1.JOB_CD
                                                   , D1.IDCS_TFB_CD
                                                   , D1.REG_BRCH_CD
                                                   , D1.MG_BRCH_CD
                                                   , D1.CUST_MG_EMP
                                                   , D1.TEL_NO
                                                   , D1.MBL_NO
                                                   , D1.EMAIL
                                                   , D1.HOME_POST
                                                   , D1.HOME_ADDR
                                                   , D1.HOME_DTL_ADDR
                                                   , D1.OFFICE_POST
                                                   , D1.OFFICE_ADDR
                                                   , D1.OFFICE_DTL_ADDR
                                                   , D1.ADDR_CNTRY_CD
                                                   , D1.ENG_POST
                                                   , D1.ENG_ADDR
                                                   , D1.ENG_DTL_ADDR
                                                   , D1.PROCS_EMPNO
                                                   , D1.PROCS_DT
                                                   , D1.PROCS_TM
                                                   , D1.NAT_CD
                                                   , D1.FRGN_ENG_NM
                                                   , D1.FRGN_ATL_ADR
                                                   , D1.REAL_POSN_NATN
                                                   , D1.REAL_POSN_KR_NM
                                                   , D1.REP_FRGNER_NATN
                                                   , D1.OFCE_NAT_CD
                                                   , D1.MAIN_NAT_CD
                                                   , D1.ABRD_RES_YN
                                                   , D1.ABRD_RES_NAT_CD
                                                   , D1.ABRD_RES_ADDR
                                              FROM (SELECT C1.CUST_ID                                                                             AS CUST_NO               /**고객번호*/
                                                         , C2.LST_ACC_NO
                                                         , CASE WHEN C3.ENC_RNMN IS NULL THEN '1'                                              
                                                                ELSE '0'                                                          
                                                            END                                                                                   AS CUST_STAT            /**고객상태*/
                                                         , TO_CHAR(ACC_MIN_ESTBDT, 'YYYYMMDD')                                                    AS ACC_MIN_ESTBDT
                                                         , C2.AC_TP                                                                               AS CUST_KND             /**개인법인구분코드*/     
                                                         , NVL((SELECT ENG_ABBR FROM CZ016C00 WHERE NAT_CD = NVL(C2.NAT_CD, C4.NAT_CD)),'')       AS CNTRY_CD                                                      
                                                         , CASE WHEN C2.DOME_FRGNER_TP = '3' THEN                                               
                                                                    CASE WHEN C2.TX_TP = '1' THEN '3'                                          
                                                                         ELSE '4'                                                       
                                                                    END                                                          
                                                                ELSE C2.DOME_FRGNER_TP                                                   
                                                           END                                                                                    AS CNTRY_KND            /**내외국인구분 */     
                                                         , C2.KR_NM                                                                               AS CUST_NM              /**고객명*/          
                                                         , NVL(C4.FRGN_ENG_NM, NVL(C6.FLANG_NM, C2.ENG_NM))                                       AS CUST_ENG_NM          /**고객영문명*/        
                                                         , '99'                                                                                   AS CMPN_SCAL_CD         /**기업규모 (데이터 없음)*/
                                                         , NVL(C4.LIST_YN, 'N')                                                                   AS LST_FLG              /**상장여부*/    
                                                         , C2.ESTBR AS REG_BRCH_CD          --등록지점코드              
                                                         , CASE WHEN C2.AC_TP IN ('2', '7') THEN TO_CHAR(C1.BADY,'YYYYMMDD')                               
                                                                ELSE TO_CHAR(C4.FNDA_DT, 'YYYYMMDD')                                          
                                                            END                                                                                   AS BIRTH_DT             /**생년월일*/   
                                                         , CASE WHEN C2.RNMN_KND IN ('06') THEN C1.ENC_RNMN                                                          
                                                                ELSE NULL                                                                                   
                                                           END                                                                                    AS BZR_NO               /**사업자등록번호*/ 
                                                         , NULL                                                                                   AS CP_NO                /**법인등록번호*/
                                                         , NULL                                                                                   AS JOB_CD               /**직업코드*/     
                                                         , C4.CORP_PVT_JOB_TP                                                                     AS IDCS_TFB_CD          /**산업분류업종코드(개인:재직회사, 법인/개인사업자:회사)*/   
                                                         , C2.MANG_DPT                                                                            AS MANG_DPT                      
                                                         , CASE WHEN C2.AC_TP = '2' OR C2.AC_TP = '4' THEN C2.AC_BR --법인은 브렌치 및 본사 팀 제외
                                                                WHEN SUBSTR(C2.MANG_DPT,1,1) = '9' THEN C2.AC_BR --본사팀이 관리점일때 제외
                                                                WHEN C2.MANG_DPT = '027' THEN '001' --넷스탁 계좌일때는 영업부로
                                                                WHEN (SELECT COUNT(1)                    
                                                                      FROM CZ035C00                    
                                                                      WHERE DPT_CD = C2.MANG_DPT                 
                                                                           AND MANG_EMP IS NULL                
                                                                           AND ENDT < SYSDATE                    
                                                                     ) > 0 THEN '001'                               -- 폐쇄지점일때
                                                                ELSE C2.MANG_DPT
                                                           END                                                                                    AS MG_BRCH_CD           /**관리지점코드*/   
                                                         , CASE WHEN C2.CUST_MG_EMP IS NULL THEN -- 폐쇄지점이거나 정상 사번이 아닐때
                                                                    (SELECT MIN(EMP_NO) EMP_NO
                                                                     FROM SHS.EA001M00 SA                                      
                                                                     WHERE SA.BEL_BR = C2.MANG_DPT 
                                                                     -- AND SA.EMP_NO LIKE '0%'     
                                                                     AND SUBSTR(SA.EMP_NO,0,2) < '70'                                
                                                                     AND SA.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                     AND SA.REPN = '0160' -- CS팀장
                                                                     GROUP BY EMP_NO
                                                                     UNION ALL
                                                                     SELECT MIN(EMP_NO) EMP_NO
                                                                     FROM SHS.EA001M00 SA                                      
                                                                     WHERE SA.BEL_BR = '001'
                                                                     --  AND SA.EMP_NO LIKE '0%'                                    
                                                                       AND SUBSTR(SA.EMP_NO,0,2) < '70'                                
                                                                       AND SA.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                       AND SA.REPN = '0160' -- CS
                                                                       AND NOT EXISTS (SELECT EMP_NO EMP_NO
                                                                                       FROM SHS.EA001M00 SA                                      
                                                                                       WHERE SA.BEL_BR = C2.MANG_DPT 
                                                                                         --AND SA.EMP_NO LIKE '0%'    
                                                                                         AND SUBSTR(SA.EMP_NO,0,2) < '70'                                     
                                                                                         AND SA.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                                         AND SA.REPN = '0160' -- CS팀장
                                                                                       ) 
                                                                     GROUP BY EMP_NO
                                                                    )    
                                                           
                                                                ELSE C2.CUST_MG_EMP
                                                           END                                                                                    AS CUST_MG_EMP
                                                         , C2.HOM_TEL                                                                             AS TEL_NO               /**전화번호*/     
                                                         , C2.HP                                                                                  AS MBL_NO               --핸드폰번호 (암호화 되있음)                                     
                                                         , C2.EMAIL_ADR                                                                           AS EMAIL                --이메일(암호화 되있음)                                                     
                                                         , C2.HOM_ZIP01||C2.HOM_ZIP02                                                             AS HOME_POST            --자택/본점 우편번호                                   
                                                         , C2.HOM_ADR01                                                                           AS HOME_ADDR            --자택/본점 주소(암호화 되있음)                                             
                                                         , C2.HOM_ADR02                                                                           AS HOME_DTL_ADDR        --자택/본점 상세주소(암호화 되있음)       
                                                         , C2.OFCE_ZIP01||C2.OFCE_ZIP02                                                           AS OFFICE_POST          --직장/사업장 우편번호                                 
                                                         , C2.OFCE_ADR01                                                                          AS OFFICE_ADDR          --직장/사업장 주소                                     
                                                         , C2.OFCE_ADR02                                                                          AS OFFICE_DTL_ADDR      --직장/사업장 상세주소                                                   
                                                         , NVL((SELECT ENG_ABBR FROM CZ016C00 WHERE NAT_CD = C6.FLANG_ADR_NAT_CD),'')             AS ADDR_CNTRY_CD        --영문주소 국가코드
                                                         , NULL                                                                                   AS ENG_POST             --영문주소 우편번호                                    
                                                         , C6.FLANG_ADR                                                                           AS ENG_ADDR             --영문주소                                             
                                                         , NULL                                                                                   AS ENG_DTL_ADDR         --영문주소 상세주소                                                                               
                                                         , C2.WRK_EMP_NO AS PROCS_EMPNO          --최종변경사번                                            
                                                         , TO_CHAR(C2.WRK_DTM,'YYYYMMDD')                                                         AS PROCS_DT             --최종변경일자                                         
                                                         , TO_CHAR(C2.WRK_DTM,'hh24miss')                                                         AS PROCS_TM             --최종변경시각
                                                         , C4.NAT_CD
                                                         , C4.FRGN_ENG_NM
                                                         , C4.FRGNER_GENDER
                                                         , C4.FRGN_ATL_ADR
                                                         , C4.REAL_POSN_NATN
                                                         , C4.REAL_POSN_KR_NM
                                                         , C4.REP_FRGNER_NATN
                                                         , C4.OFCE_NAT_CD
                                                         , C4.MAIN_NAT_CD
                                                         , C4.ABRD_RES_YN
                                                         , C4.ABRD_RES_NAT_CD
                                                         , C4.ABRD_RES_ADDR
                                                    FROM SHS.BA001M00 C1
                                                       , (SELECT B1.ENC_RNMN
                                                               , B1.LST_ACC_NO						       
                                                               , B1.AC_NO
                                                               , B1.NTS_INCMER_TP
                                                               , B1.AC_TP
                                                               , B1.DOME_FRGNER_TP
                                                               , B1.TX_TP
                                                               , B1.KR_NM
                                                               , B1.ENG_NM
                                                               , B1.NAT_CD
                                                               , B1.RNMN_KND
                                                               , B1.AC_BR
                                                               , B1.HOM_TEL
                                                               , B1.HP
                                                               , B1.EMAIL_ADR
                                                               , B1.HOM_ZIP01
                                                               , B1.HOM_ZIP02
                                                               , B1.HOM_ADR01
                                                               , B1.HOM_ADR02
                                                               , B1.OFCE_ZIP01
                                                               , B1.OFCE_ZIP02
                                                               , B1.OFCE_ADR01
                                                               , B1.OFCE_ADR02
                                                               , B1.MANG_DPT
                                                               , B1.WRK_EMP_NO
                                                               , B1.WRK_DTM
                                                               , B1.ESTBR
                                                               , B1.MANG_EMP
                                                               , B1.ACC_MIN_ESTBDT
                                                               , CASE WHEN SUBSTR(B1.MANG_EMP,0,1) <> '0' THEN  -- 일반 직원이 아닐때
                                                                          CASE WHEN SUBSTR(B1.MANG_DPT,1,1) = '9' THEN --본사일때
                                                                                   (SELECT MIN(EMP_NO) EMP_NO
                                                                                    FROM SHS.EA001M00 A                                      
                                                                                    WHERE A.BEL_BR = (SELECT AC_BR FROM BA002M00 WHERE AC_NO = B1.AC_NO)
                                                                                      AND SUBSTR(A.EMP_NO,0,2) < '70' --LIKE '0%'                             
                                                                                      AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                                      AND A.REPN = '0160' -- CS팀장
                                                                                   )
                                                                               WHEN B1.MANG_DPT = '027' THEN --넷스탁계좌일때
                                                                                   (
                                                                                    SELECT MIN(EMP_NO) EMP_NO
                                                                                    FROM SHS.EA001M00 A                                      
                                                                                    WHERE A.BEL_BR = '001' --영업부
                                                                                      AND SUBSTR(A.EMP_NO,0,2) < '70'                                   
                                                                                      AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                                      AND A.REPN = '0160' -- CS팀장
                                                                                   )
                                                                               ELSE
                                                                                   (
                                                                                    SELECT  MIN(EMP_NO) EMP_NO
                                                                                    FROM SHS.EA001M00 A                                      
                                                                                    WHERE A.BEL_BR = B1.MANG_DPT 
                                                                                    AND SUBSTR(A.EMP_NO,0,2) < '70'                                 
                                                                                    AND A.EMP_STAT IN ( '0','1') -- 재직중, 휴직                                    
                                                                                    AND A.REPN = '0160' -- CS팀장
                                                                                   )               
                                                                          END     
                                                                      ELSE B1.MANG_EMP
                                                                 END                                                                               AS CUST_MG_EMP                         
                                                          FROM (SELECT A1.ENC_RNMN 
                                                                     , A1.AC_NO
                                                                     , A2.AC_NO                                                                    AS LST_ACC_NO
                                                                     , A1.NTS_INCMER_TP
                                                                     , A1.AC_TP
                                                                     , A1.DOME_FRGNER_TP
                                                                     , A1.TX_TP
                                                                     , A1.KR_NM
                                                                     , A1.ENG_NM
                                                                     , A1.NAT_CD
                                                                     , A1.RNMN_KND
                                                                     , A1.AC_BR
                                                                     , A1.HOM_TEL
                                                                     , A1.HP
                                                                     , A1.EMAIL_ADR
                                                                     , A1.HOM_ZIP01
                                                                     , A1.HOM_ZIP02
                                                                     , A1.HOM_ADR01
                                                                     , A1.HOM_ADR02
                                                                     , A1.OFCE_ZIP01
                                                                     , A1.OFCE_ZIP02
                                                                     , A1.OFCE_ADR01
                                                                     , A1.OFCE_ADR02
                                                                     , A2.MANG_DPT
                                                                     , A2.MANG_EMP
                                                                     , A1.WRK_EMP_NO
                                                                     , A1.WRK_DTM
                                                                     , A2.ESTBR
                                                                     , MIN(A2.ESTBDT) OVER (PARTITION BY A1.ENC_RNMN)                              AS ACC_MIN_ESTBDT
                                                                     , ROW_NUMBER() OVER(PARTITION BY A1.ENC_RNMN ORDER BY (CASE WHEN A3.DPT_NM NOT LIKE '%폐쇄%' AND A2.MANG_TP = '0' THEN A2.ESTBDT
                                                                                                                                 ELSE TO_DATE('19000101', 'YYYYMMDD')
                                                                                                                            END) DESC
                                                                                                                          , DECODE(A2.MANG_TP, '0', A2.ESTBDT, TO_DATE('19000101', 'YYYYMMDD')) DESC
                                                                                                                          , A1.AC_NO DESC)                              AS ACC_NUM
                                                               FROM SHS.BA002M00 A1
                                                                  , SHS.BA003M00 A2
                                                                  , SHS.CZ035C00 A3
                                                               WHERE A1.AC_NO = A2.AC_NO
                                                                 AND A2.MANG_DPT = A3.DPT_CD
                                                               )  B1
                                                          WHERE ACC_NUM = 1  
                                                      ) C2
                                                    , (SELECT A1.ENC_RNMN
                                                       FROM SHS.BA002M00 A1
                                                       WHERE A1.AC_MANG_TP IN ('0')
                                                       GROUP BY A1.ENC_RNMN
                                                      ) C3                                          
                                                     , (SELECT ENC_RNMN
                                                             , B1.NAT_CD
                                                             , B1.FRGN_ENG_NM
                                                             , B1.FRGNER_GENDER
                                                             , B1.FRGN_ATL_ADR
                                                             , B1.FRGN_DOB
                                                             , B1.REAL_POSN_NATN
                                                             , B1.REAL_POSN_KR_NM
                                                             , B1.REP_FRGNER_NATN
                                                             , B1.OFCE_NAT_CD
                                                             , B1.MAIN_NAT_CD
                                                             , B1.ABRD_RES_YN
                                                             , B1.ABRD_RES_NAT_CD
                                                             , B1.ABRD_RES_ADDR
                                                             , B1.LIST_YN
                                                             , B1.FNDA_DT
                                                             , B1.CORP_PVT_JOB_TP
                                                       FROM (SELECT A1.ENC_RNMN
                                                                  , A1.NAT_CD
                                                                  , A1.FRGN_ENG_NM
                                                                  , A1.FRGNER_GENDER
                                                                  , A1.FRGN_ATL_ADR
                                                                  , A1.FRGN_DOB
                                                                  , A1.REAL_POSN_NATN
                                                                  , A1.REAL_POSN_KR_NM
                                                                  , A1.REP_FRGNER_NATN
                                                                  , A1.OFCE_NAT_CD
                                                                  , A1.MAIN_NAT_CD
                                                                  , A1.ABRD_RES_YN
                                                                  , A1.ABRD_RES_NAT_CD
                                                                  , A1.ABRD_RES_ADDR
                                                                  , A1.LIST_YN
                                                                  , A1.FNDA_DT
                                                                  , A1.CORP_PVT_JOB_TP
                                                                  , ROW_NUMBER() OVER(PARTITION BY A1.ENC_RNMN ORDER BY SEQ DESC)                               AS CDD_NUM
                                                             FROM SHS.ED801M00 A1
                                                             WHERE A1.OWN_AGNTER_TP = '1'
                                                             ) B1
                                                       WHERE CDD_NUM = 1      
                                                      )  C4
                                                    , SHS.BA002M99 C6
                                                    WHERE C1.ENC_RNMN = C2.ENC_RNMN
                                                      AND C1.ENC_RNMN = C3.ENC_RNMN
                                                      AND C1.ENC_RNMN = C4.ENC_RNMN(+)
                                                      AND C2.AC_NO = C6.AC_NO(+)
                                                      AND C1.CUST_ID IS NOT NULL
                                                   ) D1
                                                 , (SELECT A1.CNTRY_CD
                                                         , A1.RPT_TRTY_DSCD
                                                    FROM TB_GD_M_TRTY A1
                                                    WHERE A1.USE_YN = 'Y'
                                                   ) D2
                                              WHERE D1.CNTRY_CD  = D2.CNTRY_CD(+)
                 ;          
                 
                 v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
	         
                 COMMIT;

                 /*-------------------------------------------------------------------------------------------------------------
                 *[고객기본 생성 종료]
                 *-------------------------------------------------------------------------------------------------------------*/
                 v_btch_prgm_step := '1.05';
	         v_btch_step_nm := '[고객기본 생성 종료]';
                 v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                 CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
             END IF;

          
            /*-------------------------------------------------------------------------------------------------------------
            *[고객기본 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[고객기본 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	              
        EXCEPTION 
            WHEN define_user_error THEN        
            
                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg    := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	                
	    WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);                 
    END;

    PROCEDURE CREATE_M_ACT(   in_rpt_ym         IN VARCHAR2
                            , in_rpt_trty_dscd  IN VARCHAR2
                            , in_input_dscd     IN VARCHAR2
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                           ) IS
        /******************************************************************************
        NAME     : CREATE_M_ACT
        PURPOSE  : 고객별계좌원장 관리 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2017-12-26                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_backup_ym                                                      VARCHAR2(6)                                         ; /**실사기본 백업 보고년도 */
        v_before_rpt_ym                                                 TB_GD_M_DDLG_BS.RPT_YM%TYPE                         ;
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
        v_crcd                                                          TB_GD_M_DDLG_BS.CRCD%TYPE                           ;
        v_bs_exrt                                                       TB_GD_M_DDLG_BS.BS_EXRT%TYPE                        ;
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        v_trty_cnt                                                      NUMBER(2)                          DEFAULT  0       ;
        v_ddlg_view                                                     TB_GD_M_DDLG%ROWTYPE                                ;
        v_due_rpt_yn                                                    VARCHAR(1)                         DEFAULT  'N'     ;

	BEGIN
            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_M_ACT';
            v_btch_prgm_nm:= '고객별계좌원장 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
	    out_msg    := ' ';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';

            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;

            
            BEGIN
                SELECT A.RMND_BS_DT
                     , A.DDLG_ST_DT
                     , A.RPRT_CLSN_YN
                     , A.BS_EXRT
                 INTO
                       v_rmnd_bs_dt
                     , v_ddlg_st_dt
                     , v_rprt_clsn_yn
                     , v_bs_exrt
                FROM TB_GD_M_DDLG_BS A
                WHERE A.RPT_YM = in_rpt_ym
                  AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        v_stts_cod := '20';
                        v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
                        RAISE define_user_error;
            END;
	  
            /**동일인고객기본 배치는 실사시작일자 전에 실행*/
            IF v_ddlg_st_dt <= TO_CHAR(SYSDATE, 'YYYYMMDD') THEN
                v_stts_cod := '21';
                v_rmks    := '실사대상기본 배치는 실사시작일자 전에 실행 되어야 합니다.';
                RAISE define_user_error;
            END IF;
            
            IF v_rprt_clsn_yn = 'Y' THEN
                v_stts_cod := '22';
                v_rmks    := '보고서마감를 하였습니다. 마감해지 후 배치를 실행하세요.';
                RAISE define_user_error;
            END IF;

            /**환율과 잔액기준일자 다른 경우 계좌정보*/
            SELECT COUNT(0)
                 INTO
                   v_trty_cnt
            FROM (SELECT DISTINCT RMND_BS_DT
                       , BS_EXRT
                  FROM TB_GD_M_DDLG_BS A
                  WHERE A.RPT_YM = in_rpt_ym
                 ) B;
            
            IF v_trty_cnt < 2 AND in_rpt_trty_dscd != '01' THEN
                v_stts_cod := '22';
                v_rmks    := '기준환율과 잔액기준일자가 보고조약별로 같으면 FATCA기준으로 실행 되어야 합니다.';
                RAISE define_user_error;      
            END IF;
	    
            /**환율과 잔액기준일자 세팅*/
            SELECT RMND_BS_DT
                 , CRCD
                 INTO 
                   v_rmnd_bs_dt
                 , v_crcd
            FROM TB_GD_M_DDLG_BS A
            WHERE A.RPT_YM = in_rpt_ym
            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            

            /*-------------------------------------------------------------------------------------------------------------
            * [고객별계좌원장 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
	    v_btch_step_nm := '[고객별계좌원장 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_ACT NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);         
            COMMIT;

            DELETE FROM CRS.TB_GD_D_ACT NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);         
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[고객별계좌원장 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.03';
            v_btch_step_nm := '[고객별계좌원장 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            IF in_input_dscd = 'I' THEN

		/*-------------------------------------------------------------------------------------------------------------
                * [종합계좌원장 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
	        v_btch_step_nm := '[종합계좌원장 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt  := 0; 
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO CRS.TB_GD_M_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , CUST_NO
                                                  , ACC_NO
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , ACC_OPDT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , PROCS_EMPNO
                                                  , PROCS_DT
                                                  , PROCS_TM
                                                  )
                                                  SELECT RPT_YM
                                                       , RPT_TRTY_DSCD
                                                       , CUST_NO
                                                       , ACC_NO
                                                       , OPN_DT
                                                       , CNCL_DT
                                                       , ACC_STAT
                                                       , ACC_OPDT
                                                       , REG_BRCH_CD
                                                       , MG_BRCH_CD
                                                       , PROCS_EMPNO
                                                       , PROCS_DT
                                                       , PROCS_TM
                                                  FROM (SELECT in_rpt_ym                                                                              AS RPT_YM                /**보고년월*/
                                                             , in_rpt_trty_dscd                                                                       AS RPT_TRTY_DSCD         /**보고조약구분코드*/
                                                             , B3.CUST_ID                                                                             AS CUST_NO               /**고객번호*/
                                                             , B2.AC_NO||'00'                                                                         AS ACC_NO                /**계좌번호*/
                                                             , TO_CHAR(B2.ESTBDT, 'YYYYMMDD')                                                         AS OPN_DT                /**신규일자*/
                                                             , B5.CLSDT                                                                               AS CNCL_DT               /**해지일자*/
                                                             , B4.MANG_TP                                                                             AS ACC_STAT              /**계좌상태*/
                                                             , TO_CHAR(B2.ESTBDT, 'YYYYMMDD')                                                         AS ACC_OPDT              /**계좌개설일자*/
                                                             , B2.ESTBR                                                                               AS REG_BRCH_CD           /**등록지점코드*/
                                                             , CASE WHEN B2.AC_TP = '2' OR B2.AC_TP = '4' THEN B2.AC_BR --법인은 브렌치 및 본사 팀 제외
                                                                    WHEN SUBSTR(B2.AC_BR,1,1) = '9' THEN B2.AC_BR       --본사팀이 관리점일때 제외
                                                                    WHEN B2.MVIN_MNBR = '027' THEN '001'                --넷스탁 계좌일때는 영업부로
                                                                    WHEN (SELECT  COUNT(1)                    
                                                                          FROM SHS.CZ035C00                    
                                                                          WHERE DPT_CD = B2.MVIN_MNBR                 
                                                                            AND MANG_EMP IS NULL                
                                                                            AND ENDT < SYSDATE                    
                                                                         ) > 0 THEN '001'                               -- 폐쇄지점일때
                                                                    ELSE B2.MVIN_MNBR
                                                               END                                                                                    AS MG_BRCH_CD           /**관리지점코드*/
                                                             , B2.WRK_EMP_NO                                                                          AS PROCS_EMPNO          --최종변경사번                                         
                                                             , TO_CHAR(B2.WRK_DTM,'YYYYMMDD')                                                         AS PROCS_DT             --최종변경일자                                         
                                                             , TO_CHAR(B2.WRK_DTM,'hh24miss')                                                         AS PROCS_TM             --최종변경시각
                                                        FROM SHS.BA002M00 B2
                                                           , SHS.BA001M00 B3
                                                           , (SELECT A1.AC_NO                                                
                                                                   , DECODE(COUNT(0), 0, '3', '0')                                                    AS MANG_TP 
                                                              FROM SHS.BA003M00 A1
                                                              WHERE A1.MANG_TP = '0'
                                                              GROUP BY A1.AC_NO
                                                             ) B4                                                      
                                                           , (SELECT A1.AC_NO
                                                                   , TO_CHAR(MAX(A1.DT), 'YYYYMMDD')                                                  AS CLSDT                 /**해지일자*/
                                                              FROM SHS.BA104T00 A1                                            
                                                              GROUP BY A1.AC_NO                                            
                                                             ) B5                           
                                                        WHERE B2.ENC_RNMN = B3.ENC_RNMN
                                                          AND B2.AC_NO = B4.AC_NO
                                                          AND B2.AC_NO = B5.AC_NO(+)
                                                          AND B3.CUST_ID IS NOT NULL
                                                          AND ( B5.CLSDT IS NULL
                                                                OR B5.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                              )
                                                       ) C1
                ;

                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
		
		/*-------------------------------------------------------------------------------------------------------------
                * [종합계좌원장 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.05';
	        v_btch_step_nm := '[종합계좌원장 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


		/*-------------------------------------------------------------------------------------------------------------
                * [고객별계좌원장 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.06';
	        v_btch_step_nm := '[고객별계좌원장 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	        v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_M_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , CUST_NO
                                                  , ACC_NO
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , ACC_OPDT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , PROCS_EMPNO
                                                  , PROCS_DT
                                                  , PROCS_TM
                                                  )
                                                  SELECT RPT_YM
                                                       , RPT_TRTY_DSCD
                                                       , CUST_NO
                                                       , ACC_NO
                                                       , OPN_DT
                                                       , CNCL_DT
                                                       , ACC_STAT
                                                       , ACC_OPDT
                                                       , REG_BRCH_CD
                                                       , MG_BRCH_CD
                                                       , PROCS_EMPNO
                                                       , PROCS_DT
                                                       , PROCS_TM
                                                  FROM (SELECT in_rpt_ym                                                                              AS RPT_YM                /**보고년월*/
                                                             , in_rpt_trty_dscd                                                                       AS RPT_TRTY_DSCD         /**보고조약구분코드*/
                                                             , B3.CUST_ID                                                                             AS CUST_NO               /**고객번호*/
                                                             , B1.AC_NO||B1.AC_GDS                                                                    AS ACC_NO                /**계좌번호*/
                                                             , TO_CHAR(B1.ESTBDT, 'YYYYMMDD')                                                         AS OPN_DT                /**신규일자*/
                                                             , B4.CLSDT                                                                               AS CNCL_DT               /**해지일자*/
                                                             , B1.MANG_TP                                                                             AS ACC_STAT              /**계좌상태*/
                                                             , TO_CHAR(B1.ESTBDT, 'YYYYMMDD')                                                         AS ACC_OPDT              /**계좌개설일자*/
                                                             , B1.ESTBR                                                                               AS REG_BRCH_CD           /**등록지점코드*/
                                                             , CASE WHEN B2.AC_TP = '2' OR B2.AC_TP = '4' THEN B2.AC_BR --법인은 브렌치 및 본사 팀 제외
                                                                    WHEN SUBSTR(B2.AC_BR,1,1) = '9' THEN B2.AC_BR       --본사팀이 관리점일때 제외
                                                                    WHEN B2.MVIN_MNBR = '027' THEN '001'                --넷스탁 계좌일때는 영업부로
                                                                    WHEN (SELECT  COUNT(1)                    
                                                                          FROM SHS.CZ035C00                    
                                                                          WHERE DPT_CD = B2.MVIN_MNBR                 
                                                                            AND MANG_EMP IS NULL                
                                                                            AND ENDT < SYSDATE                    
                                                                         ) > 0 THEN '001'                               -- 폐쇄지점일때
                                                                    ELSE B2.MVIN_MNBR
                                                               END                                                                                    AS MG_BRCH_CD           /**관리지점코드*/
                                                             , B1.WRK_EMP_NO                                                                          AS PROCS_EMPNO          --최종변경사번                                         
                                                             , TO_CHAR(B1.WRK_DTM,'YYYYMMDD')                                                         AS PROCS_DT             --최종변경일자                                         
                                                             , TO_CHAR(B1.WRK_DTM,'hh24miss')                                                         AS PROCS_TM             --최종변경시각
                                                        FROM SHS.BA003M00 B1
                                                           , SHS.BA002M00 B2
                                                           , SHS.BA001M00 B3
                                                           , (SELECT A1.AC_NO
                                                                   , A1.AC_GDS
                                                                   , TO_CHAR(MAX(A1.DT), 'YYYYMMDD')                                  AS CLSDT                 /**해지일자*/
                                                              FROM SHS.BA104T00 A1
                                                              GROUP BY A1.AC_NO, A1.AC_GDS
                                                             ) B4                              
                                                        WHERE B1.AC_NO = B2.AC_NO
                                                          AND B2.ENC_RNMN = B3.ENC_RNMN
                                                          AND B1.AC_NO = B4.AC_NO(+)
                                                          AND B1.AC_GDS = B4.AC_GDS(+)
                                                          AND B3.CUST_ID IS NOT NULL
                                                          AND ( B4.CLSDT IS NULL
                                                                OR B4.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                              )
                                                       ) C1
                ;
                
		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [고객별계좌원장 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.07';
	        v_btch_step_nm := '[고객별계좌원장 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [3-0-1 종합계좌 단위 보증금/미수금/신용융자/권리평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.08';
	        v_btch_step_nm := '[3-0-1 종합계좌 단위 보증금/미수금/신용융자/권리평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	        v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                  )SELECT E1.RPT_YM       
                                                        , E1.RPT_TRTY_DSCD
                                                        , E1.ACC_NO
                                                        , E1.CUST_NO
                                                        , E1.LGRTP_CD     
                                                        , E1.MIDTP_CD     
                                                        , E1.SMTP_CD      
                                                        , E1.DETL_TP_CD   
                                                        , E1.PRD_DSCD     
                                                        , E1.ACC_OPDT     
                                                        , E1.OPN_DT       
                                                        , E1.CLSDT 
                                                        , E1.ACC_STAT     
                                                        , E1.REG_BRCH_CD  
                                                        , E1.MG_BRCH_CD   
                                                        , E1.ACT_EVL_RMND 
                                                        , E1.INT_ERN_AMT  
                                                        , E1.DVD_ERN_AMT  
                                                        , E1.ETC_ERN_AMT  
                                                        , E1.ASST_SLN_RDP_AMT
                                                        , v_crcd                                                                                                    AS CRCD
                                                        , TRUNC(E1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                     AS ACT_EVL_FRCR_RMND
                                                        , TRUNC(E1.INT_ERN_AMT / v_bs_exrt, 2)                                                                      AS INT_ERN_FRCR_AMT 
                                                        , TRUNC(E1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                      AS DVD_ERN_FRCR_AMT 
                                                        , TRUNC(E1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                      AS ETC_ERN_FRCR_AMT 
                                                        , TRUNC(E1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                 AS ASST_SLN_RDP_FRCR_AMT
                                                        , v_rmnd_bs_dt                                                                                              AS RMND_BS_DT
                                                        , 'BATCH1'                                                                                                  AS FST_ID
                                                        , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                      AS FST_DT
                                                        , 'BATCH1'                                                                                                  AS LT_ID
                                                        , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                      AS LT_DT 
                                                   FROM (SELECT in_rpt_ym                                                                                            AS RPT_YM
                                                              , in_rpt_trty_dscd                                                                                     AS RPT_TRTY_DSCD
                                                              , D1.CUST_NO                                                    
                                                              , D1.ACC_NO                                                    
                                                              , D2.LGRTP_CD                                                                                          AS LGRTP_CD
                                                              , D2.MIDTP_CD                                                                                          AS MIDTP_CD
                                                              , D2.SMTP_CD                                                                                           AS SMTP_CD
                                                              , D2.DETL_TP_CD                                                                                        AS DETL_TP_CD
                                                              , 'GDS'                                                                                                AS PRD_DSCD
                                                              , MIN(D1.ACC_OPDT)                                                                                     AS ACC_OPDT                             
                                                              , MIN(D1.ACC_OPDT)                                                                                     AS OPN_DT
                                                              , MAX(D1.CLSDT)                                                                                        AS CLSDT
                                                              , CASE WHEN MAX(D1.CLSDT) IS NULL THEN '0'                                        
                                                                     ELSE '3'                                                    
                                                                END                                                                                                  AS ACC_STAT
                                                              , NULL                                                                                                 AS REG_BRCH_CD
                                                              , NULL                                                                                                 AS MG_BRCH_CD
                                                              , SUM(NVL(D1.ACT_EVL_RMND, 0))                                                                         AS ACT_EVL_RMND
                                                              , SUM(NVL(D1.INT_ERN_AMT, 0))                                                                          AS INT_ERN_AMT
                                                              , SUM(NVL(D1.DVD_ERN_AMT, 0))                                                                          AS DVD_ERN_AMT
                                                              , 0                                                                                                    AS ETC_ERN_AMT
                                                              , 0                                                                                                    AS ASST_SLN_RDP_AMT
                                                         FROM (SELECT C1.AC_NO||'00'                                                                                 AS ACC_NO
                                                                    , C1.CUST_NO                                                    
                                                                    , C1.ACC_OPDT                                                                                    AS ACC_OPDT
                                                                    , C1.CLSDT                                                    
                                                                    , CASE WHEN C2.LV = '2'  THEN '1'                                        
                                                                           WHEN C2.LV = '3'  THEN '3'                                        
                                                                           WHEN C2.LV = '4'  THEN '3'                                        
                                                                           WHEN C2.LV = '5'  THEN '3'                                        
                                                                           WHEN C2.LV = '6'  THEN '3'                                        
                                                                           WHEN C2.LV = '7'  THEN '3'                                        
                                                                           WHEN C2.LV = '8'  THEN '4'                                        
                                                                           WHEN C2.LV = '9'  THEN '4'                                        
                                                                           WHEN C2.LV = '10' THEN '4'                                        
                                                                           WHEN C2.LV = '11' THEN '6'                                        
                                                                      END                                                                                            AS SMTP_CD       
                                                                    , CASE WHEN C2.LV = '2' THEN '101'                                        
                                                                           WHEN C2.LV = '3' THEN '301'                                        
                                                                           WHEN C2.LV = '4' THEN '302'                                        
                                                                           WHEN C2.LV = '5' THEN '303'                                        
                                                                           WHEN C2.LV = '6' THEN '304'                                        
                                                                           WHEN C2.LV = '7' THEN '305'                                        
                                                                           WHEN C2.LV = '8' THEN '401'                                        
                                                                           WHEN C2.LV = '9' THEN '402'                                        
                                                                           WHEN C2.LV = '10' THEN '403'                                        
                                                                           WHEN C2.LV = '11' THEN '601'                                            
                                                                      END                                                                                            AS DETL_TP_CD 
                                                                    , CASE WHEN C2.LV = '2'  THEN CRDEST_ASSRAM                                    
                                                                           WHEN C2.LV = '3'  THEN CSH_DFRAM                                    
                                                                           WHEN C2.LV = '4'  THEN CRDINT_NOPYAM                                    
                                                                           WHEN C2.LV = '5'  THEN ETC_LENDAM                                    
                                                                           WHEN C2.LV = '6'  THEN DEPO_MRTG_INT_NOPYAM                                
                                                                           WHEN C2.LV = '7'  THEN WRAPFEE_DFRAM                                    
                                                                           WHEN C2.LV = '8'  THEN FLOWLOAN_AM                                    
                                                                           WHEN C2.LV = '9'  THEN SELFLOAN_AM                                    
                                                                           WHEN C2.LV = '10' THEN ETC_CRD_AM                                    
                                                                           WHEN C2.LV = '11' THEN RGHT_EVLTAM                                    
                                                                      END                                                                                            AS ACT_EVL_RMND
                                                                    , C1.INT_ERN_AMT                                                
                                                                    , C1.DVD_ERN_AMT                                                
                                                               FROM (SELECT B1.AC_NO                                                
                                                                          , B2.CUST_ID                                                                               AS CUST_NO
                                                                          , B6.CLSDT                                                                                 AS CLSDT
                                                                          , NVL(B3.INT_ERN_AMT, 0)                                                                   AS INT_ERN_AMT
                                                                          , NVL(B3.DVD_ERN_AMT, 0)                                                                   AS DVD_ERN_AMT                 
                                                                          , TO_CHAR(B1.ESTBDT,'YYYYMMDD')                                                            AS ACC_OPDT
                                                                          , NVL(B3.CRDEST_ASSRAM,0)                                                                  AS CRDEST_ASSRAM        -- 신용보증금
                                                                          , NVL(B3.CSH_DFRAM    ,0)                                                                  AS CSH_DFRAM            -- 현금미수
                                                                          , NVL(B3.CRDINT_NOPYAM,0)                                                                  AS CRDINT_NOPYAM        -- 신용이자미납금
                                                                          , NVL(B3.ETC_LENDAM,0)+ NVL(B4.ETC_LENDAM,0)+NVL(B5.ETC_LENDAM,0)                          AS ETC_LENDAM           -- 기타대출(여)금 
                                                                          , NVL(B3.DEPO_MRTG_INT_NOPYAM,0) + NVL(B5.DEPO_MRTG_INT_NOPYAM,0)                          AS DEPO_MRTG_INT_NOPYAM -- 예탁담보이자미납금
                                                                          , NVL(B3.WRAPFEE_DFRAM       ,0)                                                           AS WRAPFEE_DFRAM        -- WRAP수수료미수금
                                                                          , NVL(B3.FLOWLOAN_EVLTAM,0) - NVL(B3.FLOWLOAN_AM,0)                                        AS FLOWLOAN_AM          -- 유통융자금액
                                                                          , NVL(B3.SELFLOAN_EVLTAM,0) - NVL(B3.SELFLOAN_AM,0)                                        AS SELFLOAN_AM          -- 자기융자금액
                                                                          , NVL(B3.ETC_CRD_EVLTAM ,0) - NVL(B3.ETC_CRD_AM ,0)                                        AS ETC_CRD_AM           -- 기타신용금액
                                                                          , NVL(B3.RGHT_EVLTAM,0)+NVL(B4.RGHT_EVLTAM,0)                                              AS RGHT_EVLTAM          -- 권리평가금액 
                                                                     FROM SHS.BA002M00 B1
                                                                        , SHS.BA001M00 B2   
                                                                        , (SELECT A1.AC_NO
                                                                                , SUM(NVL(A1.CSH_DFRAM, 0))                                                          AS CSH_DFRAM
                                                                                , SUM(NVL(A1.CRDINT_NOPYAM, 0))                                                      AS CRDINT_NOPYAM
                                                                                , SUM(NVL(A1.ETC_LENDAM, 0))                                                         AS ETC_LENDAM
                                                                                , SUM(NVL(A1.DEPO_MRTG_INT_NOPYAM, 0))                                               AS DEPO_MRTG_INT_NOPYAM
                                                                                , SUM(NVL(A1.FLOWLOAN_EVLTAM, 0))                                                    AS FLOWLOAN_EVLTAM
                                                                                , SUM(NVL(A1.SELFLOAN_EVLTAM, 0))                                                    AS SELFLOAN_EVLTAM
                                                                                , SUM(NVL(A1.ETC_CRD_EVLTAM, 0) )                                                    AS ETC_CRD_EVLTAM
                                                                                , SUM(NVL(A1.RGHT_EVLTAM, 0))                                                        AS RGHT_EVLTAM 
                                                                                , SUM(NVL(A1.FLOWLOAN_AM, 0))                                                        AS FLOWLOAN_AM 
                                                                                , SUM(NVL(A1.SELFLOAN_AM, 0))                                                        AS SELFLOAN_AM
                                                                                , SUM(NVL(A1.ETC_CRD_AM, 0) )                                                        AS ETC_CRD_AM  
                                                                                , SUM(NVL(A1.WRAPFEE_DFRAM, 0) )                                                     AS WRAPFEE_DFRAM  
                                                                                , SUM(NVL(A1.CRDEST_ASSRAM, 0) )                                                     AS CRDEST_ASSRAM
                                                                                , SUM(NVL(A2.INT_ERN_AMT, 0))                                                        AS INT_ERN_AMT
                                                                                , SUM(NVL(A2.DVD_ERN_AMT, 0))                                                        AS DVD_ERN_AMT
                                                                           FROM SHS.EA120T00 A1
                                                                              , (SELECT S1.AC_NO
                                                                                      , S1.AC_GDS
                                                                                      , S1.INTAM                                                                     AS INT_ERN_AMT          -- 이자금액
                                                                                      , S1.DVDAM                                                                     AS DVD_ERN_AMT          -- 배당금액
                                                                                 FROM SHS.ED905T00 S1
                                                                                 WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                                ) A2
                                                                           WHERE A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                             AND A1.AC_NO = A2.AC_NO(+)
                                                                             AND A1.AC_GDS = A2.AC_GDS(+)
                                                                           GROUP BY A1.AC_NO
                                                                          ) B3
                                                                        , (SELECT A1.AC_NO                                                    
                                                                                , SUM(NVL(A1.ETC_LENDAM, 0))                                                         AS ETC_LENDAM           --기타.대출(여)금
                                                                                , SUM(NVL(A1.RGHT_EVLTAM, 0))                                                        AS RGHT_EVLTAM          --권리.평가액
                                                                           FROM SHS.EA121T00 A1                                                    
                                                                           WHERE A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')                                    
                                                                           GROUP BY A1.AC_NO                                                    
                                                                          ) B4                                                        
                                                                        , (SELECT A1.AC_NO                                                    
                                                                                , SUM(NVL(A1.ETC_LENDAM, 0))                                                         AS ETC_LENDAM           --기타.대출(여)금
                                                                                , SUM(NVL(A1.DEPO_MRTG_INT_NOPYAM, 0))                                               AS DEPO_MRTG_INT_NOPYAM --예탁담보이자미납금
                                                                           FROM SHS.EA124T00 A1
                                                                           WHERE A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                           GROUP BY A1.AC_NO
                                                                          ) B5
                                                                       --계좌상품별 계좌 해지 일자
                                                                       , (SELECT C1.AC_NO
                                                                               , MAX(TO_CHAR(C1.DT,'YYYYMMDD'))                                                     AS CLSDT
                                                                          FROM SHS.BA104T00 C1
                                                                          GROUP BY C1.AC_NO
                                                                         ) B6
                                                                     WHERE B1.ENC_RNMN = B2.ENC_RNMN
                                                                       AND B1.AC_NO = B3.AC_NO(+)
                                                                       AND B1.AC_NO = B4.AC_NO(+)
                                                                       AND B1.AC_NO = B5.AC_NO(+)
                                                                       AND B1.AC_NO = B6.AC_NO(+)
                                                                       AND (   B6.CLSDT IS NULL
                                                                            OR B6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4)||'0101'
                                                                           )
                                                                    ) C1
                                                                  , (SELECT LEVEL LV 
                                                                     FROM DUAL 
                                                                     CONNECT BY LEVEL <= 11
                                                                    ) C2      
                                                              ) D1
                                                            , TB_GD_MAT_PRD D2
                                                         WHERE D2.RPT_YM = in_rpt_ym
                                                           AND D2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                           AND D2.LGRTP_CD = '00'                       -- 신탁계좌
                                                           AND D2.MIDTP_CD = '03'                       -- 순예탁금
                                                           AND D2.SMTP_CD IN ('1','3','4','6')
                                                           AND D2.PRD_DSCD = 'GDS'
                                                           AND D2.SMTP_CD = D1.SMTP_CD  
                                                           AND D2.DETL_TP_CD = D1.DETL_TP_CD 
                                                           AND D1.ACT_EVL_RMND <> 0
                                                           AND D1.CUST_NO IS NOT NULL
                                                         GROUP BY D1.CUST_NO, D1.ACC_NO, D2.LGRTP_CD, D2.MIDTP_CD, D2.SMTP_CD, D2.DETL_TP_CD
                                                        ) E1
                ;

		v_btch_cnt  :=  NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [3-0-1 종합계좌 단위 보증금/미수금/신용융자/권리평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.09';
	        v_btch_step_nm := '[3-0-1 종합계좌 단위 보증금/미수금/신용융자/권리평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-0 계좌 예수금 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.10';
	        v_btch_step_nm := '[4-0 계좌 예수금 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	        v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                  )SELECT E1.RPT_YM
                                                        , E1.RPT_TRTY_DSCD
                                                        , E1.ACC_NO
                                                        , E1.CUST_NO
                                                        , E1.LGRTP_CD
                                                        , E1.MIDTP_CD
                                                        , E1.SMTP_CD
                                                        , E1.DETL_TP_CD
                                                        , E1.PRD_DSCD
                                                        , E1.ACC_OPDT
                                                        , E1.OPN_DT
                                                        , E1.CNCL_DT
                                                        , E1.ACC_STAT
                                                        , NULL                                                                                                                                        AS REG_BRCH_CD
                                                        , NULL                                                                                                                                        AS MG_BRCH_CD
                                                        , E1.ACT_EVL_RMND
                                                        , E1.INT_ERN_AMT
                                                        , E1.DVD_ERN_AMT
                                                        , E1.ETC_ERN_AMT
                                                        , E1.ASST_SLN_RDP_AMT
                                                        , E1.CRCD
                                                        , E1.ACT_EVL_FRCR_RMND
                                                        , E1.INT_ERN_FRCR_AMT
                                                        , E1.DVD_ERN_FRCR_AMT
                                                        , E1.ETC_ERN_FRCR_AMT
                                                        , E1.ASST_SLN_RDP_FRCR_AMT
                                                        , E1.RMND_BS_DT
                                                        , E1.FST_ID
                                                        , E1.FST_DT
                                                        , E1.LT_ID
                                                        , E1.LT_DT
                                                   FROM (SELECT in_rpt_ym                                                                                                                             AS RPT_YM
                                                              , in_rpt_trty_dscd                                                                                                                      AS RPT_TRTY_DSCD           
                                                              , D1.CUST_NO                                                                                      
                                                              , D1.ACC_NO                                                                                                                             AS ACC_NO    
                                                              , D1.LGRTP_CD                                                                                                                           AS LGRTP_CD
                                                              , D1.MIDTP_CD                                                                                                                           AS MIDTP_CD
                                                              , D1.SMTP_CD                                                                                                                            AS SMTP_CD
                                                              , D1.DETL_TP_CD                                                                                                                         AS DETL_TP_CD
                                                              , 'GDS'                                                                                                                                 AS PRD_DSCD
                                                              , D1.ACC_OPDT                                                                                     
                                                              , D1.ACC_OPDT                                                                                                                           AS OPN_DT 
                                                              , D1.CLSDT                                                                                                                              AS CNCL_DT           
                                                              , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                                     
                                                                     ELSE '3'                                                                                 
                                                                END                                                                                                                                   AS ACC_STAT
                                                              , D1.ACT_EVL_RMND                                                                                 
                                                              , D1.INT_ERN_AMT                                                                                  
                                                              , D1.DVD_ERN_AMT                                                                                  
                                                              , D1.ETC_ERN_AMT                                                                                  
                                                              , D1.ASST_SLN_RDP_AMT                                                                             
                                                              , v_crcd                                                                                                                                AS CRCD
                                                              , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                                 AS ACT_EVL_FRCR_RMND
                                                              , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                                  AS INT_ERN_FRCR_AMT 
                                                              , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                                  AS DVD_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                                  AS ETC_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                             AS ASST_SLN_RDP_FRCR_AMT
                                                              , v_rmnd_bs_dt                                                                                                                          AS RMND_BS_DT
                                                              , 'BATCH1'                                                                                                                              AS FST_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                                  AS FST_DT
                                                              , 'BATCH1'                                                                                                                              AS LT_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                                  AS LT_DT 
                                                         FROM (SELECT C3.CUST_ID                                                                                                                      AS CUST_NO           
                                                                    , C1.AC_NO||C1.AC_GDS                                                                                                             AS ACC_NO
                                                                    , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                                   AS ACC_OPDT                                                                                            
                                                                    , C5.CLSDT
                                                                    , NVL(C4.ACT_EVL_RMND, 0)                                                                                                         AS ACT_EVL_RMND
                                                                    , NVL(C6.INT_ERN_AMT, 0)                                                                                                          AS INT_ERN_AMT
                                                                    , NVL(C6.DVD_ERN_AMT, 0)                                                                                                          AS DVD_ERN_AMT
                                                                    , 0                                                                                                                               AS ETC_ERN_AMT
                                                                    , 0                                                                                                                               AS ASST_SLN_RDP_AMT
                                                                    , '00'                                                                                                                            AS LGRTP_CD
                                                                    , '03'                                                                                                                            AS MIDTP_CD
                                                                    , '7'                                                                                                                             AS SMTP_CD
                                                                    , '701'                                                                                                                           AS DETL_TP_CD 
                                                               FROM SHS.BA003M00 C1
                                                                  , SHS.BA002M00 C2
                                                                  , SHS.BA001M00 C3
                                                                  , (SELECT B1.AC_NO
                                                                          , B1.AC_GDS
                                                                          , NVL(B1.ENTR,0)                                                                                                            AS ACT_EVL_RMND
                                                                          , 0                                                                                                                         AS ETC_ERN_AMT
                                                                          , 0                                                                                                                         AS ASST_SLN_RDP_AMT
                                                                          , B1.MANG_TP                                                                             
                                                                     FROM SHS.EA120T00 B1                                                                             
                                                                     WHERE B1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                     UNION ALL
                                                                     SELECT B1.AC_NO
                                                                          , B1.AC_GDS
                                                                          , NVL(B1.ENTR,0)                                                                                                            AS ACT_EVL_RMND
                                                                          , 0                                                                                                                         AS ETC_ERN_AMT
                                                                          , 0                                                                                                                         AS ASST_SLN_RDP_AMT
                                                                          , B1.MANG_TP                                                                            
                                                                     FROM SHS.EA121T00 B1                                                                            
                                                                     WHERE B1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                     UNION ALL
                                                                     SELECT B1.AC_NO
                                                                          , B1.AC_GDS
                                                                          , NVL(ENTR,0)                                                                                                              AS ACT_EVL_RMND -- 선물예수금 = 마감시 예수금 +  익일결제금액
                                                                          , 0                                                                                                                        AS ETC_ERN_AMT
                                                                          , 0                                                                                                                        AS ASST_SLN_RDP_AMT
                                                                          , MANG_TP                                                                                
                                                                     FROM SHS.EA122T00 B1                                                                            
                                                                     WHERE B1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')                       
                                                                     UNION ALL
                                                                     SELECT B1.AC_NO
                                                                          , B1.AC_GDS
                                                                          , NVL(B1.ENTR,0)                                                                                                           AS ACT_EVL_RMND
                                                                          , 0                                                                                                                        AS ETC_ERN_AMT
                                                                          , 0                                                                                                                        AS ASST_SLN_RDP_AMT
                                                                          , B1.MANG_TP                                                                            
                                                                     FROM SHS.EA124T00 B1                                                                            
                                                                     WHERE B1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                    ) C4
                                                                  , (SELECT A1.AC_NO
                                                                          , A1.AC_GDS
                                                                          , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                           AS CLSDT
                                                                     FROM SHS.BA104T00 A1
                                                                     GROUP BY A1.AC_NO, A1.AC_GDS
                                                                    ) C5
                                                                  , (SELECT S1.AC_NO
                                                                          , S1.AC_GDS
                                                                          , S1.INTAM                                                                                                                 AS INT_ERN_AMT  -- 이자금액
                                                                          , S1.DVDAM                                                                                                                 AS DVD_ERN_AMT  -- 배당금액
                                                                     FROM SHS.ED905T00 S1
                                                                     WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                    ) C6
                                                               WHERE C1.AC_NO = C2.AC_NO
                                                                 AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                 AND C1.AC_NO = C4.AC_NO(+)
                                                                 AND C1.AC_GDS = C4.AC_GDS(+)
                                                                 AND C1.AC_NO = C5.AC_NO(+)
                                                                 AND C1.AC_GDS = C5.AC_GDS(+)
                                                                 AND C1.AC_NO = C6.AC_NO(+)
                                                                 AND C1.AC_GDS = C6.AC_GDS(+)
                                                                 AND C3.CUST_ID IS NOT NULL
                                                                 AND (   C5.CLSDT IS NULL
                                                                      OR C5.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4)||'0101'
                                                                     )
                                                              ) D1
                                                        ) E1
                ;
		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-0 계좌 예수금 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.11';
	        v_btch_step_nm := '[4-0 계좌 예수금 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [4-1 주식보통잔고평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.12';
	        v_btch_step_nm := '[4-1 주식보통잔고평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	        v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                      AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                               AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.ACC_NO                                                                                                                      AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                    AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                    AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                     AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                  AS DETL_TP_CD
                                                             , 'CTS'                                                                                                                          AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                    AS OPN_DT 
                                                             , D1.CLSDT                                                                                                                       AS CNCL_DT           
                                                             , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                          
                                                               END                                                                                                                            AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D1.INT_ERN_AMT                                                                           
                                                             , D1.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                         AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                          AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                           AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                           AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                           AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                      AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                   AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                       AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                           AS FST_DT
                                                             , 'BATCH1'                                                                                                                       AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                           AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                               AS CUST_NO  
                                                                   , C1.AC_NO||C1.AC_GDS                                                                                                      AS ACC_NO
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                            AS ACC_OPDT                                                                                            
                                                                   , C6.CLSDT     
                                                                   , C4.LGRTP_CD                                                                                                              AS LGRTP_CD
                                                                   , C4.MIDTP_CD                                                                                                              AS MIDTP_CD
                                                                   , C4.SMTP_CD                                                                                                               AS SMTP_CD
                                                                   , C4.DETL_TP_CD                                                                                                            AS DETL_TP_CD
                                                                   , 'CTS'                                                                                                                    AS PRD_DSCD
                                                                   , NVL(C4.ACT_EVL_RMND, 0)                                                                                                  AS ACT_EVL_RMND
                                                                   , NVL(C5.INT_ERN_AMT, 0)                                                                                                   AS INT_ERN_AMT
                                                                   , NVL(C5.DVD_ERN_AMT, 0)                                                                                                   AS DVD_ERN_AMT
                                                                   , 0                                                                                                                        AS ETC_ERN_AMT
                                                                   , 0                                                                                                                        AS ASST_SLN_RDP_AMT                                               
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.SE_TP                               
                                                                         , A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A3.LGRTP_CD                                                                                                       AS LGRTP_CD
                                                                         , A3.MIDTP_CD                                                                                                       AS MIDTP_CD
                                                                         , A3.SMTP_CD                                                                                                        AS SMTP_CD
                                                                         , A3.DETL_TP_CD                                                                                                     AS DETL_TP_CD
                                                                         , SUM(NVL(A1.EVLTAM, 0))                                                                                            AS ACT_EVL_RMND
                                                                    FROM SHS.EA111T00 A1                        -- 일별 계좌보통잔고
                                                                       , SHS.MS001M00 A2                        -- 주식종목 마스타
                                                                       , CRS.TB_GD_MAT_PRD A3                   -- 금융상품기준
                                                                    WHERE A1.STK_CD               = A2.STK_CD(+)
                                                                      AND NVL(A2.STK_GRP_ID,'00') = A3.MIDTP_CD
                                                                      AND A2.MKT_BEL_TP           = A3.SMTP_CD            -- 11부종목,22부종목,3DR,4MUTUAL FUND,5KOSDAQ,6비상장장외종목,7OTCBB,8신주인수권증권,9수익증권(하이일드),A리츠,B신주인수권증서,CETF,D선박투자회사,EELW,F투융자회사,G신주인수권증권(코스닥),H신주인수권증서(코스닥),IKONEX,JETN
                                                                      AND (CASE WHEN STK_GRP_ID = 'ST' AND MKT_BEL_TP IN ('1','2') THEN NVL(ODSTK_PRSTK_TP,'_')
                                                                                ELSE '_'
                                                                           END 
                                                                          )                       = A3.DETL_TP_CD
                                                                      AND A1.SE_TP = '1'                        --1주식,2채권,3CD,4CP,5수익증권,6RP,7신주인수권증권,8지수선물(옵션),9지수옵션,A해외주식,B외화,C개별주식옵션,D신주인수권증서,E해외펀드,FELW,G해외채권,H해외신주인수권증권,K전자단기사채,LELS,MDLS,NETN,P기타선물,Q기타옵션,R퇴직연금,SSTAR선물,T신탁,W주식선물
                                                                      AND A3.LGRTP_CD = '001'
                                                                      AND A3.PRD_DSCD = 'CTS'
                                                                      AND A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                      AND A3.RPT_YM = in_rpt_ym
                                                                      AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                    GROUP BY A1.SE_TP, A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                   ) C4
                                                                 , (SELECT A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A1.INTAM                                                                                                           AS INT_ERN_AMT  -- 이자금액
                                                                         , A1.DVDAM                                                                                                           AS DVD_ERN_AMT  -- 배당금액
                                                                    FROM SHS.ED905T00 A1                                                                
                                                                    WHERE A1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)                                                    
                                                                   ) C5                                                                         
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6      
                                                              WHERE C1.AC_NO = C2.AC_NO
                                                                AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                AND C1.AC_NO = C4.AC_NO
                                                                AND C1.AC_GDS = C4.AC_GDS
                                                                AND C1.AC_NO = C5.AC_NO(+)
                                                                AND C1.AC_GDS = C5.AC_GDS(+)
                                                                AND C1.AC_NO = C6.AC_NO(+)
                                                                AND C1.AC_GDS = C6.AC_GDS(+)
                                                                AND C3.CUST_ID IS NOT NULL
                                                                AND (   C6.CLSDT IS NULL
                                                                     OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                    )                              
                                                             ) D1
                                                       ) E1
                ;
		
		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-1 주식보통잔고평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.13';
	        v_btch_step_nm := '[4-1 주식보통잔고평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [4-2 일반채권잔고평가금액 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.14';
	        v_btch_step_nm := '[4-2 일반채권잔고평가금액 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                  )SELECT E1.RPT_YM
                                                        , E1.RPT_TRTY_DSCD
                                                        , E1.ACC_NO
                                                        , E1.CUST_NO
                                                        , E1.LGRTP_CD
                                                        , E1.MIDTP_CD
                                                        , E1.SMTP_CD
                                                        , E1.DETL_TP_CD
                                                        , E1.PRD_DSCD
                                                        , E1.ACC_OPDT
                                                        , E1.OPN_DT
                                                        , E1.CNCL_DT
                                                        , E1.ACC_STAT
                                                        , NULL                                                                                                                                        AS REG_BRCH_CD
                                                        , NULL                                                                                                                                        AS MG_BRCH_CD
                                                        , E1.ACT_EVL_RMND
                                                        , E1.INT_ERN_AMT
                                                        , E1.DVD_ERN_AMT
                                                        , E1.ETC_ERN_AMT
                                                        , E1.ASST_SLN_RDP_AMT
                                                        , E1.CRCD
                                                        , E1.ACT_EVL_FRCR_RMND
                                                        , E1.INT_ERN_FRCR_AMT
                                                        , E1.DVD_ERN_FRCR_AMT
                                                        , E1.ETC_ERN_FRCR_AMT
                                                        , E1.ASST_SLN_RDP_FRCR_AMT
                                                        , E1.RMND_BS_DT
                                                        , E1.FST_ID
                                                        , E1.FST_DT
                                                        , E1.LT_ID
                                                        , E1.LT_DT
                                                   FROM (SELECT in_rpt_ym                                                                                                                      AS RPT_YM
                                                              , in_rpt_trty_dscd                                                                                                               AS RPT_TRTY_DSCD           
                                                              , D1.CUST_NO                                                                               
                                                              , D1.ACC_NO   
                                                              , D1.LGRTP_CD                                                                                                                    AS LGRTP_CD
                                                              , D1.MIDTP_CD                                                                                                                    AS MIDTP_CD
                                                              , D1.SMTP_CD                                                                                                                     AS SMTP_CD
                                                              , D1.DETL_TP_CD                                                                                                                  AS DETL_TP_CD
                                                              , 'CTS'                                                                                                                          AS PRD_DSCD
                                                              , D1.ACC_OPDT                                                                              
                                                              , D1.ACC_OPDT                                                                                                                    AS OPN_DT 
                                                              , D1.CLSDT                                                                                                                       AS CNCL_DT           
                                                              , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                     ELSE '3'                                                                          
                                                                END                                                                                                                            AS ACC_STAT
                                                              , D1.ACT_EVL_RMND                                                                          
                                                              , D1.INT_ERN_AMT                                                                           
                                                              , D1.DVD_ERN_AMT                                                                           
                                                              , D1.ETC_ERN_AMT                                                                           
                                                              , D1.ASST_SLN_RDP_AMT                                                                      
                                                              , v_crcd                                                                                                                         AS CRCD
                                                              , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                          AS ACT_EVL_FRCR_RMND
                                                              , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                           AS INT_ERN_FRCR_AMT 
                                                              , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                           AS DVD_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                           AS ETC_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                      AS ASST_SLN_RDP_FRCR_AMT
                                                              , v_rmnd_bs_dt                                                                                                                   AS RMND_BS_DT
                                                              , 'BATCH1'                                                                                                                       AS FST_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                           AS FST_DT
                                                              , 'BATCH1'                                                                                                                       AS LT_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                           AS LT_DT 
                                                         FROM (SELECT C3.CUST_ID                                                                                                               AS CUST_NO  
                                                                    , C1.AC_NO||C1.AC_GDS                                                                                                      AS ACC_NO
                                                                    , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                            AS ACC_OPDT                                                                                            
                                                                    , C6.CLSDT    
                                                                    , C4.LGRTP_CD                                                                                                              AS LGRTP_CD
                                                                    , C4.MIDTP_CD                                                                                                              AS MIDTP_CD
                                                                    , C4.SMTP_CD                                                                                                               AS SMTP_CD
                                                                    , C4.DETL_TP_CD                                                                                                            AS DETL_TP_CD
                                                                    , 'CTS'                                                                                                                    AS PRD_DSCD
                                                                    , NVL(C4.ACT_EVL_RMND, 0)                                                                                                  AS ACT_EVL_RMND
                                                                    , NVL(C5.INT_ERN_AMT, 0)                                                                                                   AS INT_ERN_AMT
                                                                    , NVL(C5.DVD_ERN_AMT, 0)                                                                                                   AS DVD_ERN_AMT
                                                                    , 0                                                                                                                        AS ETC_ERN_AMT
                                                                    , 0                                                                                                                        AS ASST_SLN_RDP_AMT                                                        
                                                               FROM SHS.BA003M00 C1
                                                                  , SHS.BA002M00 C2
                                                                  , SHS.BA001M00 C3
                                                                  , (SELECT A1.SE_TP                               
                                                                          , A1.AC_NO
                                                                          , A1.AC_GDS
                                                                          , A3.LGRTP_CD                                                                                                        AS LGRTP_CD
                                                                          , A3.MIDTP_CD                                                                                                        AS MIDTP_CD
                                                                          , A3.SMTP_CD                                                                                                         AS SMTP_CD
                                                                          , A3.DETL_TP_CD                                                                                                      AS DETL_TP_CD
                                                                          , SUM(NVL(A1.EVLTAM, 0))                                                                                             AS ACT_EVL_RMND                  
                                                                     FROM SHS.EA111T00 A1  -- 일별 계좌보통잔고
                                                                        , SHS.SB002M00 A2  -- 채권종목 마스타
                                                                        , CRS.TB_GD_MAT_PRD A3  -- 금융상품기준
                                                                     WHERE A1.STK_CD = A2.STK_CD(+)
                                                                       AND NVL(A2.ELS_TP,'0') = A3.MIDTP_CD
                                                                       AND NVL(A2.ABRD_BOND_TP,'1') = A3.SMTP_CD
                                                                       AND NVL(A2.ACCOUNTING,'5') = A3.DETL_TP_CD
                                                                       AND A1.SE_TP IN ('2','G') -- 2:채권G:해외채권
                                                                       AND NVL(A2.ELS_TP,'0') = '0'       -- 일반채권
                                                                       AND A3.LGRTP_CD = '002'     -- 채권
                                                                       AND A3.PRD_DSCD = 'CTS'
                                                                       AND A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                       AND A3.RPT_YM = in_rpt_ym
                                                                       AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                     GROUP BY A1.SE_TP ,NVL(A2.ELS_TP,'0'), A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                    ) C4
                                                                 , (SELECT S1.AC_NO
                                                                         , S1.AC_GDS
                                                                         , S1.INTAM                                                                     AS INT_ERN_AMT  -- 이자금액
                                                                         , S1.DVDAM                                                                     AS DVD_ERN_AMT  -- 배당금액
                                                                    FROM SHS.ED905T00 S1
                                                                    WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                   ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                               WHERE C1.AC_NO = C2.AC_NO
                                                                 AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                 AND C1.AC_NO = C4.AC_NO
                                                                 AND C1.AC_GDS = C4.AC_GDS
                                                                 AND C1.AC_NO = C5.AC_NO(+)
                                                                 AND C1.AC_GDS = C5.AC_GDS(+)
                                                                 AND C1.AC_NO = C6.AC_NO(+)
                                                                 AND C1.AC_GDS = C6.AC_GDS(+)
                                                                 AND C3.CUST_ID IS NOT NULL
                                                                 AND (   C6.CLSDT IS NULL
                                                                      OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                     )
                                                              ) D1
                                                        ) E1
                ;
		
		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                
		COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-2 일반채권잔고평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.15';
	        v_btch_step_nm := '[4-2 일반채권잔고평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-3 ELS/DLS(채권)잔고평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.16';
	        v_btch_step_nm := '[4-3 ELS/DLS(채권)잔고평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                   , RPT_TRTY_DSCD
                                                   , ACC_NO
                                                   , CUST_NO
                                                   , LGRTP_CD
                                                   , MIDTP_CD
                                                   , SMTP_CD
                                                   , DETL_TP_CD
                                                   , PRD_DSCD
                                                   , ACC_OPDT
                                                   , OPN_DT
                                                   , CNCL_DT
                                                   , ACC_STAT
                                                   , REG_BRCH_CD
                                                   , MG_BRCH_CD
                                                   , ACT_EVL_RMND
                                                   , INT_ERN_AMT
                                                   , DVD_ERN_AMT
                                                   , ETC_ERN_AMT
                                                   , ASST_SLN_RDP_AMT
                                                   , CRCD
                                                   , ACT_EVL_FRCR_RMND
                                                   , INT_ERN_FRCR_AMT
                                                   , DVD_ERN_FRCR_AMT
                                                   , ETC_ERN_FRCR_AMT
                                                   , ASST_SLN_RDP_FRCR_AMT
                                                   , RMND_BS_DT
                                                   , FST_ID
                                                   , FST_DT
                                                   , LT_ID
                                                   , LT_DT
                                                  )SELECT E1.RPT_YM
                                                        , E1.RPT_TRTY_DSCD
                                                        , E1.ACC_NO
                                                        , E1.CUST_NO
                                                        , E1.LGRTP_CD
                                                        , E1.MIDTP_CD
                                                        , E1.SMTP_CD
                                                        , E1.DETL_TP_CD
                                                        , E1.PRD_DSCD
                                                        , E1.ACC_OPDT
                                                        , E1.OPN_DT
                                                        , E1.CNCL_DT
                                                        , E1.ACC_STAT
                                                        , NULL                                                                                                                                 AS REG_BRCH_CD
                                                        , NULL                                                                                                                                 AS MG_BRCH_CD
                                                        , E1.ACT_EVL_RMND
                                                        , E1.INT_ERN_AMT
                                                        , E1.DVD_ERN_AMT
                                                        , E1.ETC_ERN_AMT
                                                        , E1.ASST_SLN_RDP_AMT
                                                        , E1.CRCD
                                                        , E1.ACT_EVL_FRCR_RMND
                                                        , E1.INT_ERN_FRCR_AMT
                                                        , E1.DVD_ERN_FRCR_AMT
                                                        , E1.ETC_ERN_FRCR_AMT
                                                        , E1.ASST_SLN_RDP_FRCR_AMT
                                                        , E1.RMND_BS_DT
                                                        , E1.FST_ID
                                                        , E1.FST_DT
                                                        , E1.LT_ID
                                                        , E1.LT_DT
                                                   FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                              , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                              , D1.CUST_NO                                                                               
                                                              , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                              , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                              , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                              , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                              , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                              , 'CTS'                                                                                                                         AS PRD_DSCD
                                                              , D1.ACC_OPDT                                                                              
                                                              , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                              , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                              , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                     ELSE '3'                                                                         
                                                                END                                                                                                                           AS ACC_STAT
                                                              , D1.ACT_EVL_RMND                                                                          
                                                              , D1.INT_ERN_AMT                                                                           
                                                              , D1.DVD_ERN_AMT                                                                           
                                                              , D1.ETC_ERN_AMT                                                                           
                                                              , D1.ASST_SLN_RDP_AMT                                                                      
                                                              , v_crcd                                                                                                                        AS CRCD
                                                              , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                              , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                              , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                              , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                              , 'BATCH1'                                                                                                                      AS FST_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                              , 'BATCH1'                                                                                                                      AS LT_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                         FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                    , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                    , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                    , C6.CLSDT    
                                                                    , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                    , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                    , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                    , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                    , 'CTS'                                                                                                                   AS PRD_DSCD
                                                                    , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                    , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                    , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                    , 0                                                                                                                       AS ETC_ERN_AMT
                                                                    , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                               FROM SHS.BA003M00 C1
                                                                  , SHS.BA002M00 C2
                                                                  , SHS.BA001M00 C3
                                                                  , (SELECT B1.SE_TP                               
                                                                          , B1.AC_NO
                                                                          , B1.AC_GDS
                                                                          , B3.LGRTP_CD                                                                                                       AS LGRTP_CD
                                                                          , B3.MIDTP_CD                                                                                                       AS MIDTP_CD
                                                                          , B3.SMTP_CD                                                                                                        AS SMTP_CD
                                                                          , B3.DETL_TP_CD                                                                                                     AS DETL_TP_CD
                                                                          , SUM(NVL(B1.EVLTAM, 0))                                                                                            AS ACT_EVL_RMND                  
                                                                     FROM SHS.EA111T00 B1  -- 일별 계좌보통잔고
                                                                        , (SELECT LIST_STK_CD                                                                                                 AS STK_CD
                                                                                , SCR_POS_TP                                                                                                  AS FTA_MIDTP
                                                                                , POS_GDS_TP                                                                                                  AS FTA_SMTP
                                                                                , PRINAM_GRN_TP                                                                                               AS FTA_DETL_TP
                                                                           FROM SHS.BI005M00 A1
                                                                              , SHS.BI005M10 A2
                                                                              , SHS.SB002M00 A3
                                                                           WHERE A1.SCRDT = A2.SCRDT
                                                                             AND A1.POSCO_SEQ = A2.POSCO_SEQ
                                                                             AND A1.LIST_STK_CD = A3.STK_CD
                                                                             AND SCR_POS_TP IN ('7','8')
                                                                             AND LIST_STK_CD IS NOT NULL
                                                                             AND NVL(A3.ELS_TP,'0') <> '0'      -- ELS/DLS
                                                                           GROUP BY LIST_STK_CD, SCR_POS_TP, POS_GDS_TP, PRINAM_GRN_TP
                                                                          ) B2
                                                                        , CRS.TB_GD_MAT_PRD B3  -- 금융상품기준
                                                                     WHERE B1.STK_CD = B2.STK_CD
                                                                       AND B2.FTA_MIDTP = B3.MIDTP_CD
                                                                       AND B2.FTA_SMTP = B3.SMTP_CD
                                                                       AND B2.FTA_DETL_TP = B3.DETL_TP_CD      
                                                                       AND B1.SE_TP = '2'     -- 채권
                                                                       AND B3.LGRTP_CD = '002'   -- 채권
                                                                       AND B3.PRD_DSCD = 'CTS'
                                                                       AND B1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                       AND B3.RPT_YM = in_rpt_ym
                                                                       AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                     GROUP BY B1.SE_TP, B1.AC_NO, B1.AC_GDS, B3.LGRTP_CD, B3.MIDTP_CD, B3.SMTP_CD, B3.DETL_TP_CD
                                                                    ) C4
                                                                 , (SELECT S1.AC_NO
                                                                         , S1.AC_GDS
                                                                         , S1.INTAM                                                                                                           AS INT_ERN_AMT  -- 이자금액
                                                                         , S1.DVDAM                                                                                                           AS DVD_ERN_AMT  -- 배당금액
                                                                    FROM SHS.ED905T00 S1
                                                                    WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                   ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                               WHERE C1.AC_NO = C2.AC_NO
                                                                 AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                 AND C1.AC_NO = C4.AC_NO
                                                                 AND C1.AC_GDS = C4.AC_GDS
                                                                 AND C1.AC_NO = C5.AC_NO(+)
                                                                 AND C1.AC_GDS = C5.AC_GDS(+)
                                                                 AND C1.AC_NO = C6.AC_NO(+)
                                                                 AND C1.AC_GDS = C6.AC_GDS(+)
                                                                 AND C3.CUST_ID IS NOT NULL
                                                                 AND (   C6.CLSDT IS NULL
                                                                      OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                     )
                                                              ) D1
                                                        ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-3 ELS/DLS(채권)잔고평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.16';
	        v_btch_step_nm := '[4-3 ELS/DLS(채권)잔고평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-4  CD/CP/RP잔고평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.17';
	        v_btch_step_nm := '[4-4  CD/CP/RP잔고평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                             , 'CTS'                                                                                                                         AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                             , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                             , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                         
                                                               END                                                                                                                           AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D1.INT_ERN_AMT                                                                           
                                                             , D1.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                        AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                      AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                             , 'BATCH1'                                                                                                                      AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                   , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                   , C6.CLSDT     
                                                                   , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                   , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                   , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                   , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                   , 'CTS'                                                                                                                   AS PRD_DSCD
                                                                   , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                   , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                   , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                   , 0                                                                                                                       AS ETC_ERN_AMT
                                                                   , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.SE_TP                               
                                                                         , A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A3.LGRTP_CD                                                                                                       AS LGRTP_CD
                                                                         , A3.MIDTP_CD                                                                                                       AS MIDTP_CD
                                                                         , A3.SMTP_CD                                                                                                        AS SMTP_CD
                                                                         , A3.DETL_TP_CD                                                                                                     AS DETL_TP_CD
                                                                         , SUM(NVL(A1.EVLTAM, 0))                                                                                            AS ACT_EVL_RMND                  
                                                                    FROM SHS.EA111T00 A1               -- 일별 계좌보통잔고
                                                                       , SHS.SF001C00 A2             
                                                                       , CRS.TB_GD_MAT_PRD A3          -- 금융상품기준
                                                                    WHERE A1.STK_CD   = A2.RP_FND_CD(+)
                                                                      AND A1.SE_TP IN ('3','4','6')    -- 3CD,4CP,6RP
                                                                      AND A3.LGRTP_CD = '005'          -- 단기상품
                                                                      AND A3.MIDTP_CD = DECODE(A1.SE_TP,'3','01','4','02','6','03')
                                                                      AND ( ( A1.SE_TP IN ('6')   
                                                                              AND A2.RP_TP = A3.SMTP_CD     
                                                                            ) 
                                                                            OR(A1.SE_TP IN ('3','4'))
                                                                          )
                                                                      AND A3.PRD_DSCD = 'CTS'
                                                                      AND A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                      AND A3.RPT_YM = in_rpt_ym
                                                                      AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                    GROUP BY A1.SE_TP, A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                   ) C4
                                                                , (SELECT S1.AC_NO
                                                                        , S1.AC_GDS
                                                                        , S1.INTAM                                                                     AS INT_ERN_AMT  -- 이자금액
                                                                        , S1.DVDAM                                                                     AS DVD_ERN_AMT  -- 배당금액
                                                                   FROM SHS.ED905T00 S1
                                                                   WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                  ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                              WHERE C1.AC_NO = C2.AC_NO
                                                                AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                AND C1.AC_NO = C4.AC_NO
                                                                AND C1.AC_GDS = C4.AC_GDS
                                                                AND C1.AC_NO = C5.AC_NO(+)
                                                                AND C1.AC_GDS = C5.AC_GDS(+)
                                                                AND C1.AC_NO = C6.AC_NO(+)
                                                                AND C1.AC_GDS = C6.AC_GDS(+)
                                                                AND C3.CUST_ID IS NOT NULL
                                                                AND (   C6.CLSDT IS NULL
                                                                      OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                     )
                                                             ) D1
                                                       ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-4  CD/CP/RP잔고평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.18';
	        v_btch_step_nm := '[4-4  CD/CP/RP잔고평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [4-5 수익증권평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.19';
	        v_btch_step_nm := '[4-5 수익증권평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )
                                                  SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                             , 'CTS'                                                                                                                         AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                             , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                             , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                         
                                                               END                                                                                                                           AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D1.INT_ERN_AMT                                                                           
                                                             , D1.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                        AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                      AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                             , 'BATCH1'                                                                                                                      AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                   , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                   , C6.CLSDT     
                                                                   , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                   , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                   , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                   , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                   , 'CTS'                                                                                                                   AS PRD_DSCD
                                                                   , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                   , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                   , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                   , 0                                                                                                                       AS ETC_ERN_AMT
                                                                   , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A3.LGRTP_CD                                                                                                       AS LGRTP_CD
                                                                         , A3.MIDTP_CD                                                                                                       AS MIDTP_CD
                                                                         , A3.SMTP_CD                                                                                                        AS SMTP_CD
                                                                         , A3.DETL_TP_CD                                                                                                     AS DETL_TP_CD
                                                                         , SUM(NVL(A1.EVLT_AM, 0))                                                                                           AS ACT_EVL_RMND                  
                                                                    FROM SHS.EA117T00 A1   -- 일별 수익증권잔고
                                                                       , SHS.BF501M00 A2  -- 펀드정보 
                                                                       , CRS.TB_GD_MAT_PRD A3  -- 금융상품기준
                                                                    WHERE A1.FND_CD           = A2.FND_CD
                                                                      AND A3.LGRTP_CD         = '003'         -- 펀드
                                                                      AND A2.FND_GDS_TP       = A3.MIDTP_CD
                                                                      AND A2.FSS_INDR_INVT_TP = A3.SMTP_CD
                                                                      AND A3.PRD_DSCD         = 'CTS'
                                                                      AND A1.DT               = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                      AND A3.RPT_YM           = in_rpt_ym
                                                                      AND A3.RPT_TRTY_DSCD    = in_rpt_trty_dscd
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                   ) C4
                                                                , (SELECT S1.AC_NO
                                                                        , S1.AC_GDS
                                                                        , S1.INTAM                                                                                                           AS INT_ERN_AMT  -- 이자금액
                                                                        , S1.DVDAM                                                                                                           AS DVD_ERN_AMT  -- 배당금액
                                                                   FROM SHS.ED905T00 S1
                                                                   WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                  ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                              WHERE C1.AC_NO = C2.AC_NO
                                                                AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                AND C1.AC_NO = C4.AC_NO
                                                                AND C1.AC_GDS = C4.AC_GDS
                                                                AND C1.AC_NO = C5.AC_NO(+)
                                                                AND C1.AC_GDS = C5.AC_GDS(+)
                                                                AND C1.AC_NO = C6.AC_NO(+)
                                                                AND C1.AC_GDS = C6.AC_GDS(+)
                                                                AND C3.CUST_ID IS NOT NULL
                                                                AND (   C6.CLSDT IS NULL
                                                                     OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                    )
                                                             ) D1
                                                       ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-5 수익증권평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.20';
	        v_btch_step_nm := '[4-5 수익증권평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


		/*-------------------------------------------------------------------------------------------------------------
                * [4-6 신탁자산평가금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.21';
	        v_btch_step_nm := '[4-6 신탁자산평가금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )
                                                  SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                             , 'GDS'                                                                                                                         AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                             , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                             , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                         
                                                               END                                                                                                                           AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D1.INT_ERN_AMT                                                                           
                                                             , D1.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                        AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                      AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                             , 'BATCH1'                                                                                                                      AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                   , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                   , C6.CLSDT     
                                                                   , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                   , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                   , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                   , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                   , 'GDS'                                                                                                                   AS PRD_DSCD
                                                                   , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                   , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                   , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                   , 0                                                                                                                       AS ETC_ERN_AMT
                                                                   , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A3.LGRTP_CD                                                                                                       AS LGRTP_CD
                                                                         , A3.MIDTP_CD                                                                                                       AS MIDTP_CD
                                                                         , A3.SMTP_CD                                                                                                        AS SMTP_CD
                                                                         , A3.DETL_TP_CD                                                                                                     AS DETL_TP_CD
                                                                         , SUM(NVL(A1.MKTPR_EVLT_AM, 0))                                                                                     AS ACT_EVL_RMND                  
                                                                    FROM SHS.BT301M00 A1   -- 일별 수익증권잔고
                                                                       , CRS.TB_GD_MAT_PRD A3  -- 금융상품기준
                                                                    WHERE A3.LGRTP_CD      = '70'         -- 신탁계좌
                                                                      AND A1.AC_GDS        = A3.MIDTP_CD
                                                                      AND A3.PRD_DSCD      = 'GDS'
                                                                      AND A1.DT            = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                      AND A3.RPT_YM        = in_rpt_ym
                                                                      AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                   ) C4
                                                                , (SELECT S1.AC_NO
                                                                        , S1.AC_GDS
                                                                        , S1.INTAM                                                                     AS INT_ERN_AMT  -- 이자금액
                                                                        , S1.DVDAM                                                                     AS DVD_ERN_AMT  -- 배당금액
                                                                   FROM SHS.ED905T00 S1
                                                                   WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                  ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                              WHERE C1.AC_NO = C2.AC_NO
                                                                AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                AND C1.AC_NO = C4.AC_NO
                                                                AND C1.AC_GDS = C4.AC_GDS
                                                                AND C1.AC_NO = C5.AC_NO(+)
                                                                AND C1.AC_GDS = C5.AC_GDS(+)
                                                                AND C1.AC_NO = C6.AC_NO(+)
                                                                AND C1.AC_GDS = C6.AC_GDS(+)
                                                                AND C3.CUST_ID IS NOT NULL
                                                                AND (   C6.CLSDT IS NULL
                                                                     OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                    )
                                                             ) D1
                                                       ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-6 신탁자산평가금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.22';
	        v_btch_step_nm := '[4-6 신탁자산평가금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-2 담보금/대출금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.23';
	        v_btch_step_nm := '[4-7-2 담보금/대출금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                  )
                                                   SELECT E1.RPT_YM
                                                        , E1.RPT_TRTY_DSCD
                                                        , E1.ACC_NO
                                                        , E1.CUST_NO
                                                        , E1.LGRTP_CD
                                                        , E1.MIDTP_CD
                                                        , E1.SMTP_CD
                                                        , E1.DETL_TP_CD
                                                        , E1.PRD_DSCD
                                                        , E1.ACC_OPDT
                                                        , E1.OPN_DT
                                                        , E1.CNCL_DT
                                                        , E1.ACC_STAT
                                                        , NULL                                                                                                                                 AS REG_BRCH_CD
                                                        , NULL                                                                                                                                 AS MG_BRCH_CD
                                                        , E1.ACT_EVL_RMND
                                                        , E1.INT_ERN_AMT
                                                        , E1.DVD_ERN_AMT
                                                        , E1.ETC_ERN_AMT
                                                        , E1.ASST_SLN_RDP_AMT
                                                        , E1.CRCD
                                                        , E1.ACT_EVL_FRCR_RMND
                                                        , E1.INT_ERN_FRCR_AMT
                                                        , E1.DVD_ERN_FRCR_AMT
                                                        , E1.ETC_ERN_FRCR_AMT
                                                        , E1.ASST_SLN_RDP_FRCR_AMT
                                                        , E1.RMND_BS_DT
                                                        , E1.FST_ID
                                                        , E1.FST_DT
                                                        , E1.LT_ID
                                                        , E1.LT_DT
                                                   FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                              , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                              , D1.CUST_NO                                                                               
                                                              , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                              , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                              , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                              , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                              , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                              , 'GDS'                                                                                                                         AS PRD_DSCD
                                                              , D1.ACC_OPDT                                                                              
                                                              , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                              , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                              , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                     ELSE '3'                                                                         
                                                                END                                                                                                                           AS ACC_STAT
                                                              , D1.ACT_EVL_RMND                                                                          
                                                              , D1.INT_ERN_AMT                                                                           
                                                              , D1.DVD_ERN_AMT                                                                           
                                                              , D1.ETC_ERN_AMT                                                                           
                                                              , D1.ASST_SLN_RDP_AMT                                                                      
                                                              , v_crcd                                                                                                                        AS CRCD
                                                              , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                              , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                              , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                              , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                              , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                              , 'BATCH1'                                                                                                                      AS FST_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                              , 'BATCH1'                                                                                                                      AS LT_ID
                                                              , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                         FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                    , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                    , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                    , C6.CLSDT     
                                                                    , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                    , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                    , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                    , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                    , 'GDS'                                                                                                                   AS PRD_DSCD
                                                                    , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                    , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                    , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                    , 0                                                                                                                       AS ETC_ERN_AMT
                                                                    , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                               FROM SHS.BA003M00 C1
                                                                  , SHS.BA002M00 C2
                                                                  , SHS.BA001M00 C3
                                                                  , (SELECT A1.AC_NO
                                                                          , A1.AC_GDS
                                                                          , A3.LGRTP_CD                                                                                                        AS LGRTP_CD
                                                                          , A3.MIDTP_CD                                                                                                        AS MIDTP_CD
                                                                          , A3.SMTP_CD                                                                                                         AS SMTP_CD
                                                                          , A3.DETL_TP_CD                                                                                                      AS DETL_TP_CD
                                                                          , CASE WHEN A3.DETL_TP_CD = '201' AND A1.DEPO_MRTG_LEND_KND = '2' 
                                                                                     THEN SUM(NVL(MRTGAM,0))                                                                                   -- 매도증권담보금
                                                                                 WHEN A3.DETL_TP_CD = '202' AND A1.DEPO_MRTG_LEND_KND NOT IN ('2','7')                                         
                                                                                     THEN SUM(NVL(MRTGAM    ,0))                                                                               -- 예탁담보담보금
                                                                                 WHEN A3.DETL_TP_CD = '501' AND A1.DEPO_MRTG_LEND_KND = '2'                                                  
                                                                                     THEN SUM(NVL(ORN_LENDAM,0)) - SUM(NVL(RPYAM,0))                                                           -- 매도증권대출금
                                                                                 WHEN A3.DETL_TP_CD = '502' AND A1.DEPO_MRTG_LEND_KND NOT IN ('2','7')                                         
                                                                                     THEN SUM(NVL(A1.ORN_LENDAM,0)) - SUM(NVL(RPYAM,0))                                                        -- 예탁담보대출금                   
                                                                            END                                                                                                                AS ACT_EVL_RMND               
                                                                     FROM SHS.EA118T00 A1  -- 일별 담보대출잔고  
                                                                        , CRS.TB_GD_MAT_PRD A3  -- 금융상품기준
                                                                     WHERE A3.LGRTP_CD = '00'         -- 신탁계좌
                                                                       AND A3.MIDTP_CD = '03'         -- 순예탁금
                                                                       AND A3.SMTP_CD IN ('2','5')    -- 2:담보금 5:대출금
                                                                       AND A3.PRD_DSCD = 'GDS'
                                                                       AND A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                       AND A3.RPT_YM = in_rpt_ym
                                                                       AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                     GROUP BY A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD, A1.DEPO_MRTG_LEND_KND
                                                                    ) C4
                                                                 , (SELECT S1.AC_NO
                                                                         , S1.AC_GDS
                                                                         , S1.INTAM                                                                     AS INT_ERN_AMT  -- 이자금액
                                                                         , S1.DVDAM                                                                     AS DVD_ERN_AMT  -- 배당금액
                                                                    FROM SHS.ED905T00 S1
                                                                    WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                   ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                               WHERE C1.AC_NO = C2.AC_NO
                                                                 AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                 AND C1.AC_NO = C4.AC_NO
                                                                 AND C1.AC_GDS = C4.AC_GDS
                                                                 AND C1.AC_NO = C5.AC_NO(+)
                                                                 AND C1.AC_GDS = C5.AC_GDS(+)
                                                                 AND C1.AC_NO = C6.AC_NO(+)
                                                                 AND C1.AC_GDS = C6.AC_GDS(+)
                                                                 AND C3.CUST_ID IS NOT NULL
                                                                 AND (   C6.CLSDT IS NULL
                                                                      OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                     )
                                                              ) D1
                                                        ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-2 담보금/대출금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.24';
	        v_btch_step_nm := '[4-7-2 담보금/대출금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-3 수익증권담보금/대출금액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.25';
	        v_btch_step_nm := '[4-7-3 수익증권담보금/대출금액 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )
                                                  SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.ACC_NO                                                                                                                     AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                             , 'GDS'                                                                                                                         AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                             , D1.CLSDT                                                                                                                      AS CNCL_DT           
                                                             , CASE WHEN D1.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                         
                                                               END                                                                                                                           AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D1.INT_ERN_AMT                                                                           
                                                             , D1.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                        AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D1.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D1.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                      AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                             , 'BATCH1'                                                                                                                      AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                   , C1.AC_NO||C1.AC_GDS                                                                                                     AS ACC_NO
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT                                                                                            
                                                                   , C6.CLSDT     
                                                                   , C4.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                   , C4.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                   , C4.SMTP_CD                                                                                                              AS SMTP_CD
                                                                   , C4.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                   , 'GDS'                                                                                                                   AS PRD_DSCD
                                                                   , NVL(C4.ACT_EVL_RMND, 0)                                                                                                 AS ACT_EVL_RMND
                                                                   , NVL(C5.INT_ERN_AMT, 0)                                                                                                  AS INT_ERN_AMT
                                                                   , NVL(C5.DVD_ERN_AMT, 0)                                                                                                  AS DVD_ERN_AMT
                                                                   , 0                                                                                                                       AS ETC_ERN_AMT
                                                                   , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                                        
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , A3.LGRTP_CD                                                                                                        AS LGRTP_CD
                                                                         , A3.MIDTP_CD                                                                                                        AS MIDTP_CD
                                                                         , A3.SMTP_CD                                                                                                         AS SMTP_CD
                                                                         , A3.DETL_TP_CD                                                                                                      AS DETL_TP_CD
                                                                         , CASE WHEN A3.DETL_TP_CD = '203' -- 수익증권담보담보금
                                                                                   THEN SUM(NVL(MRTGAM,0))                        
                                                                                WHEN A3.DETL_TP_CD = '503' -- 수익증권담보대출금
                                                                                   THEN SUM(NVL(ORN_LENDAM,0))- SUM(NVL(RPYAM,0))
                                                                           END                                                                                                                ACT_EVL_RMND               
                                                                    FROM SHS.EA119T00 A1             -- 일별 수익증권담보대출잔고
                                                                       , CRS.TB_GD_MAT_PRD A3        -- 금융상품기준
                                                                    WHERE A3.LGRTP_CD = '00'         -- 신탁계좌
                                                                      AND A3.MIDTP_CD = '03'         -- 순예탁금
                                                                      AND A3.SMTP_CD IN ('2','5')    -- 2:담보금 5:대출금
                                                                      AND A3.DETL_TP_CD IN ('203','503')
                                                                      AND A3.PRD_DSCD = 'GDS'
                                                                      AND A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                      AND A3.RPT_YM = in_rpt_ym
                                                                      AND A3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS, A3.LGRTP_CD, A3.MIDTP_CD, A3.SMTP_CD, A3.DETL_TP_CD
                                                                   ) C4
                                                                , (SELECT S1.AC_NO
                                                                         , S1.AC_GDS
                                                                         , S1.INTAM                                                                                                          AS INT_ERN_AMT  -- 이자금액
                                                                         , S1.DVDAM                                                                                                          AS DVD_ERN_AMT  -- 배당금액
                                                                    FROM SHS.ED905T00 S1
                                                                    WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                                  ) C5
                                                                 , (SELECT A1.AC_NO                                                                    
                                                                         , A1.AC_GDS                                                                    
                                                                         , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                                     AS CLSDT
                                                                    FROM SHS.BA104T00 A1
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C6
                                                              WHERE C1.AC_NO = C2.AC_NO
                                                                AND C2.ENC_RNMN = C3.ENC_RNMN
                                                                AND C1.AC_NO = C4.AC_NO
                                                                AND C1.AC_GDS = C4.AC_GDS
                                                                AND C1.AC_NO = C5.AC_NO(+)
                                                                AND C1.AC_GDS = C5.AC_GDS(+)
                                                                AND C1.AC_NO = C6.AC_NO(+)
                                                                AND C1.AC_GDS = C6.AC_GDS(+)
                                                                AND C3.CUST_ID IS NOT NULL
                                                                AND (   C6.CLSDT IS NULL
                                                                      OR C6.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                                     )
                                                             ) D1
                                                       ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-3 수익증권담보금/대출금액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.26';
	        v_btch_step_nm := '[4-7-3 수익증권담보금/대출금액 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-4 선물옵션자산 계산 --금상 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.27';
	        v_btch_step_nm := '[4-7-4 선물옵션자산 계산 --금상 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_D_ACT NOLOGGING ( RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , ACC_NO
                                                  , CUST_NO
                                                  , LGRTP_CD
                                                  , MIDTP_CD
                                                  , SMTP_CD
                                                  , DETL_TP_CD
                                                  , PRD_DSCD
                                                  , ACC_OPDT
                                                  , OPN_DT
                                                  , CNCL_DT
                                                  , ACC_STAT
                                                  , REG_BRCH_CD
                                                  , MG_BRCH_CD
                                                  , ACT_EVL_RMND
                                                  , INT_ERN_AMT
                                                  , DVD_ERN_AMT
                                                  , ETC_ERN_AMT
                                                  , ASST_SLN_RDP_AMT
                                                  , CRCD
                                                  , ACT_EVL_FRCR_RMND
                                                  , INT_ERN_FRCR_AMT
                                                  , DVD_ERN_FRCR_AMT
                                                  , ETC_ERN_FRCR_AMT
                                                  , ASST_SLN_RDP_FRCR_AMT
                                                  , RMND_BS_DT
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                 )
                                                  SELECT E1.RPT_YM
                                                       , E1.RPT_TRTY_DSCD
                                                       , E1.ACC_NO
                                                       , E1.CUST_NO
                                                       , E1.LGRTP_CD
                                                       , E1.MIDTP_CD
                                                       , E1.SMTP_CD
                                                       , E1.DETL_TP_CD
                                                       , E1.PRD_DSCD
                                                       , E1.ACC_OPDT
                                                       , E1.OPN_DT
                                                       , E1.CNCL_DT
                                                       , E1.ACC_STAT
                                                       , NULL                                                                                                                                 AS REG_BRCH_CD
                                                       , NULL                                                                                                                                 AS MG_BRCH_CD
                                                       , E1.ACT_EVL_RMND
                                                       , E1.INT_ERN_AMT
                                                       , E1.DVD_ERN_AMT
                                                       , E1.ETC_ERN_AMT
                                                       , E1.ASST_SLN_RDP_AMT
                                                       , E1.CRCD
                                                       , E1.ACT_EVL_FRCR_RMND
                                                       , E1.INT_ERN_FRCR_AMT
                                                       , E1.DVD_ERN_FRCR_AMT
                                                       , E1.ETC_ERN_FRCR_AMT
                                                       , E1.ASST_SLN_RDP_FRCR_AMT
                                                       , E1.RMND_BS_DT
                                                       , E1.FST_ID
                                                       , E1.FST_DT
                                                       , E1.LT_ID
                                                       , E1.LT_DT
                                                  FROM (SELECT in_rpt_ym                                                                                                                     AS RPT_YM
                                                             , in_rpt_trty_dscd                                                                                                              AS RPT_TRTY_DSCD           
                                                             , D1.CUST_NO                                                                               
                                                             , D1.AC_NO||D1.AC_GDS                                                                                                           AS ACC_NO    
                                                             , D1.LGRTP_CD                                                                                                                   AS LGRTP_CD
                                                             , D1.MIDTP_CD                                                                                                                   AS MIDTP_CD
                                                             , D1.SMTP_CD                                                                                                                    AS SMTP_CD
                                                             , D1.DETL_TP_CD                                                                                                                 AS DETL_TP_CD
                                                             , 'CTS'                                                                                                                         AS PRD_DSCD
                                                             , D1.ACC_OPDT                                                                              
                                                             , D1.ACC_OPDT                                                                                                                   AS OPN_DT 
                                                             , D3.CLSDT                                                                                                                      AS CNCL_DT           
                                                             , CASE WHEN D3.CLSDT IS NULL THEN '0'                                                              
                                                                    ELSE '3'                                                                         
                                                               END                                                                                                                           AS ACC_STAT
                                                             , D1.ACT_EVL_RMND                                                                          
                                                             , D2.INT_ERN_AMT                                                                           
                                                             , D2.DVD_ERN_AMT                                                                           
                                                             , D1.ETC_ERN_AMT                                                                           
                                                             , D1.ASST_SLN_RDP_AMT                                                                      
                                                             , v_crcd                                                                                                                        AS CRCD
                                                             , TRUNC(D1.ACT_EVL_RMND / v_bs_exrt, 2)                                                                                         AS ACT_EVL_FRCR_RMND
                                                             , TRUNC(D2.INT_ERN_AMT / v_bs_exrt, 2)                                                                                          AS INT_ERN_FRCR_AMT 
                                                             , TRUNC(D2.DVD_ERN_AMT / v_bs_exrt, 2)                                                                                          AS DVD_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ETC_ERN_AMT / v_bs_exrt, 2)                                                                                          AS ETC_ERN_FRCR_AMT 
                                                             , TRUNC(D1.ASST_SLN_RDP_AMT / v_bs_exrt, 2)                                                                                     AS ASST_SLN_RDP_FRCR_AMT
                                                             , v_rmnd_bs_dt                                                                                                                  AS RMND_BS_DT
                                                             , 'BATCH1'                                                                                                                      AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS FST_DT
                                                             , 'BATCH1'                                                                                                                      AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                                          AS LT_DT 
                                                        FROM (SELECT C3.CUST_ID                                                                                                              AS CUST_NO  
                                                                   , C1.AC_NO
                                                                   , C1.AC_GDS
                                                                   , TO_CHAR(C1.ESTBDT,'YYYYMMDD')                                                                                           AS ACC_OPDT
                                                                   , C5.LGRTP_CD                                                                                                             AS LGRTP_CD
                                                                   , C5.MIDTP_CD                                                                                                             AS MIDTP_CD
                                                                   , C5.SMTP_CD                                                                                                              AS SMTP_CD
                                                                   , C5.DETL_TP_CD                                                                                                           AS DETL_TP_CD
                                                                   , 'CTS'                                                                                                                   AS PRD_DSCD
                                                                   -- 예탁자산 = 예탁대용 + 옵션평가금액 + 선물차금(당일,갱신,최종) + 옵션결제대금 - 선물수수료
                                                                   , (  SUM(  NVL(C5.OP_EVLTAM       ,0)
                                                                            + NVL(C5.FU_CDT_DIFAM    ,0) + NVL(C5.FU_RENV_DIFAM    ,0) + NVL(C5.FU_LST_STL_DIFAM,0)
                                                                            + NVL(C5.OP_STLAM        ,0) + NVL(C5.STKOP_STLAM      ,0) - NVL(C5.FU_FEE          ,0)
                                                                           )
                                                                      + MAX(NVL(C4.DEPO_SB,0))
                                                                     )                                                                                                                       AS ACT_EVL_RMND
                                                                   , 0                                                                                                                       AS ETC_ERN_AMT
                                                                   , 0                                                                                                                       AS ASST_SLN_RDP_AMT                                               
                                                              FROM SHS.BA003M00 C1
                                                                 , SHS.BA002M00 C2
                                                                 , SHS.BA001M00 C3
                                                                 , (SELECT A1.AC_NO
                                                                         , A1.AC_GDS
                                                                         , SUM(NVL(A1.DEPO_SB, 0))                                                                                           AS DEPO_SB      
                                                                    FROM SHS.EA122T00 A1
                                                                    WHERE A1.DT = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                    GROUP BY A1.AC_NO, A1.AC_GDS
                                                                   ) C4
                                                                 , (SELECT B1.AC_NO
                                                                         , B1.AC_GDS
                                                                         , B1.FUOP_DETL_TP
                                                                         , B1.FUOP_GDS_TP 
                                                                         , B1.STK_CD
                                                                         , B2.LGRTP_CD   
                                                                         , B2.MIDTP_CD   
                                                                         , B2.SMTP_CD    
                                                                         , B2.DETL_TP_CD 
                                                                         , B2.GD_CD      
                                                                         , SUM(NVL(B1.OP_EVLTAM       ,0))                                                                  AS OP_EVLTAM
                                                                         , SUM(NVL(B1.FU_CDT_DIFAM    ,0))                                                                  AS FU_CDT_DIFAM
                                                                         , SUM(NVL(B1.FU_RENV_DIFAM   ,0))                                                                  AS FU_RENV_DIFAM
                                                                         , SUM(NVL(B1.FU_LST_STL_DIFAM,0))                                                                  AS FU_LST_STL_DIFAM
                                                                         , SUM(NVL(B1.OP_STLAM        ,0))                                                                  AS OP_STLAM
                                                                         , SUM(NVL(B1.STKOP_STLAM     ,0))                                                                  AS STKOP_STLAM
                                                                         , SUM(NVL(B1.FU_FEE          ,0))                                                                  AS FU_FEE
                                                                    FROM (--  옵션평가금액
                                                                          SELECT A2.FUOP_DETL_TP
                                                                                , A2.FUOP_GDS_TP
                                                                                , A1.STK_CD
                                                                                , A1.AC_NO
                                                                                , A1.AC_GDS
                                                                                , (  NVL(SUM(NVL(A1.CDT_BUY_UNSTL_ENGGQT,0)),0)
                                                                                   - NVL(SUM(NVL(A1.CDT_SEL_UNSTL_ENGGQT,0)),0))
                                                                                   * TRUNC(A2.DL_UNIT_SHA * NVL(A3.BASPR,0)
                                                                                  )                                                                                    AS OP_EVLTAM
                                                                                , 0                                                                                    AS FU_CDT_DIFAM      -- 선물당일차금
                                                                                , 0                                                                                    AS FU_RENV_DIFAM     -- 선물갱신차금
                                                                                , 0                                                                                    AS FU_LST_STL_DIFAM  -- 선물최종결제차금
                                                                                , 0                                                                                    AS OP_STLAM          -- 지수옵션
                                                                                , 0                                                                                    AS STKOP_STLAM       -- 주식옵션
                                                                                , 0                                                                                    AS FU_FEE            -- 수수료
                                                                           FROM SHS.BC120T00 A1 -- 선물옵션미결제약정잔고
                                                                              , SHS.BC002M00 A2
                                                                              , SHS.BC207C00 A3  -- 선물옵션 일별결제지수
                                                                           WHERE A1.STK_CD        = A2.STK_CD
                                                                             AND A1.STK_CD        = A3.STK_CD
                                                                             AND A1.ENGG_DT       = A3.DLDT
                                                                             AND A2.FUOP_DETL_TP IN ('2','3')  -- 옵션
                                                                             AND A1.ENGG_DT       = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                           GROUP BY A2.FUOP_DETL_TP, A2.FUOP_GDS_TP, A1.STK_CD, A2.DL_UNIT_SHA, NVL(A3.BASPR,0), A1.AC_NO, A1.AC_GDS
                                                                           UNION ALL
                                                                           -- 선물차금(당일/갱신/최종결제)
                                                                           SELECT A1.FUOP_DETL_TP
                                                                                , A1.FUOP_GDS_TP
                                                                                , A2.STK_CD
                                                                                , A2.AC_NO
                                                                                , A2.AC_GDS
                                                                                , 0   OP_EVLTAM
                                                                                , SUM(NVL(FU_CDT_DIPRFT, 0))     - SUM(NVL(FU_CDT_DILOS, 0))                           AS FU_CDT_DIFAM      -- 선물당일차금
                                                                                , SUM(NVL(FU_RENV_DIPRFT, 0))    - SUM(NVL(FU_RENV_DILOS, 0))                          AS FU_RENV_DIFAM     -- 선물갱신차금
                                                                                , SUM(NVL(FU_LST_STL_DIPRFT, 0)) - SUM(NVL(FU_LST_STL_DILOS, 0))                       AS FU_LST_STL_DIFAM  -- 선물최종결제차금
                                                                                , 0                                                                                    AS OP_STLAM        -- 지수옵션
                                                                                , 0                                                                                    AS STKOP_STLAM     -- 주식옵션
                                                                                , 0                                                                                    AS FU_FEE          -- 수수료
                                                                           FROM SHS.BC002M00 A1  -- 선물옵션 종목MASTER
                                                                              , SHS.BC143T00 A2  -- 선물결제내역
                                                                           WHERE A1.STK_CD    = A2.STK_CD
                                                                             AND A2.DLDT      = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                           GROUP BY A1.FUOP_DETL_TP, A1.FUOP_GDS_TP, A2.STK_CD , A2.AC_NO, A2.AC_GDS
                                                                           UNION ALL
                                                                           -- 결제대금/수수료
                                                                           SELECT A1.FUOP_DETL_TP
                                                                                , A1.FUOP_GDS_TP
                                                                                , A2.STK_CD
                                                                                , A2.AC_NO
                                                                                , A2.AC_GDS
                                                                                , 0                                                                                    AS OP_EVLTAM
                                                                                , 0                                                                                    AS FU_CDT_DIFAM      -- 선물당일차금
                                                                                , 0                                                                                    AS FU_RENV_DIFAM     -- 선물갱신차금
                                                                                , 0                                                                                    AS FU_LST_STL_DIFAM  -- 선물최종결제차금
                                                                                , SUM(   DECODE(A1.FUOP_GDS_TP,'2',1,'D',1,0) -- 미국달러옵션 지수옵션에 포함
                                                                                      * ( (DECODE(A2.FUOP_TR_TP,'01',1,'07',1,'02',-1,'08',-1,0) * NVL(A2.ENGGAM,0)))
                                                                                     )                                                                                 AS OP_STLAM     -- 지수옵션
                                                                                , SUM( DECODE(A1.FUOP_GDS_TP,'3',1,0)
                                                                                       * ( (DECODE(A2.FUOP_TR_TP,'01',1,'07',1,'02',-1,'08',-1,0) * NVL(A2.ENGGAM,0)))
                                                                                     )                                                                                 AS STKOP_STLAM  -- 주식옵션
                                                                                , SUM(DECODE(FUOP_DETL_TP,'1', NVL(FEE,0),0))                                          AS FU_FEE
                                                                           FROM SHS.BC002M00 A1  -- 선물옵션 종목MASTER
                                                                              , SHS.BC102T00 A2  -- 선물옵션 매매내역
                                                                           WHERE A1.STK_CD        = A2.STK_CD
                                                                             AND A2.FUOP_TR_TP    IN ('01','02','07','08')  -- 매수/매도
                                                                             AND A2.DLDT          = TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD')
                                                                           GROUP BY A1.FUOP_DETL_TP, A1.FUOP_GDS_TP, A2.STK_CD , A2.AC_NO, A2.AC_GDS
                                                                          ) B1
                                                                        , TB_GD_MAT_PRD B2
                                                                        , TB_GD_MAT_PRD B3
                                                                     WHERE B2.RPT_YM           = in_rpt_ym
                                                                       AND B2.RPT_TRTY_DSCD    = in_rpt_trty_dscd
                                                                       AND B2.RPT_YM           = B3.RPT_YM
                                                                       AND B2.RPT_TRTY_DSCD    = B3.RPT_TRTY_DSCD
                                                                       AND B1.FUOP_DETL_TP     = B2.MIDTP_CD
                                                                       AND B1.FUOP_GDS_TP      = B2.SMTP_CD
                                                                       AND B1.AC_GDS           = B3.MIDTP_CD                 
                                                                       AND B2.LGRTP_CD         = '004'         -- 선물옵션 
                                                                       AND B2.PRD_DSCD         = 'CTS'
                                                                       AND B3.PRD_DSCD         = 'GDS'
                                                                     GROUP BY B1.AC_NO
                                                                              , B1.AC_GDS
                                                                              , B1.FUOP_DETL_TP
                                                                              , B1.FUOP_GDS_TP 
                                                                              , B1.STK_CD
                                                                              , B2.LGRTP_CD   
                                                                              , B2.MIDTP_CD   
                                                                              , B2.SMTP_CD    
                                                                              , B2.DETL_TP_CD 
                                                                              , B2.GD_CD
                                                                   ) C5
                                                             WHERE C1.AC_NO = C2.AC_NO
                                                               AND C2.ENC_RNMN = C3.ENC_RNMN
                                                               AND C1.AC_NO = C4.AC_NO(+)
                                                               AND C1.AC_GDS = C4.AC_GDS(+)
                                                               AND C1.AC_NO = C5.AC_NO
                                                               AND C1.AC_GDS = C5.AC_GDS
                                                               AND C5.GD_CD IS NOT NULL
                                                               AND C3.CUST_ID IS NOT NULL
                                                             GROUP BY C3.CUST_ID
                                                                  , C1.AC_NO
                                                                  , C1.AC_GDS
                                                                  , TO_CHAR(C1.ESTBDT,'YYYYMMDD')
                                                                  , C5.LGRTP_CD
                                                                  , C5.MIDTP_CD
                                                                  , C5.SMTP_CD
                                                                  , C5.DETL_TP_CD 
                                                            ) D1
                                                          , (SELECT S1.AC_NO
                                                                  , S1.AC_GDS
                                                                  , S1.INTAM                                                                                         AS INT_ERN_AMT  -- 이자금액
                                                                  , S1.DVDAM                                                                                         AS DVD_ERN_AMT  -- 배당금액
                                                             FROM SHS.ED905T00 S1
                                                             WHERE S1.TRGT_YY = SUBSTR(v_rmnd_bs_dt, 1, 4)
                                                            ) D2
                                                          , (SELECT A1.AC_NO                                                                    
                                                                  , A1.AC_GDS                                                                    
                                                                  , MAX(TO_CHAR(A1.DT,'YYYYMMDD'))                                                                   AS CLSDT
                                                             FROM SHS.BA104T00 A1
                                                             GROUP BY A1.AC_NO, A1.AC_GDS
                                                            ) D3
                                                        WHERE D1.AC_NO = D2.AC_NO(+)
                                                         AND D1.AC_GDS = D2.AC_GDS(+)
                                                         AND D1.AC_NO = D3.AC_NO(+)
                                                         AND D1.AC_GDS = D3.AC_GDS(+)
                                                         AND (   D3.CLSDT IS NULL
                                                              OR D3.CLSDT >= SUBSTR(v_rmnd_bs_dt, 1, 4) || '0101'
                                                             )                           
                                                       ) E1
                ;

		v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
		
		/*-------------------------------------------------------------------------------------------------------------
                * [4-7-4 선물옵션자산 계산 --금상 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.28';
	        v_btch_step_nm := '[4-7-4 선물옵션자산 계산 --금상 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            END IF;


            /*-------------------------------------------------------------------------------------------------------------
            *[고객별계좌원장 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[고객별계좌원장 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

        EXCEPTION 
            WHEN define_user_error THEN        
            
                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg    := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	                
	    WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);               
    END;

    PROCEDURE CREATE_XCP_CRP( in_rpt_ym         IN VARCHAR2
                            , in_rpt_trty_dscd  IN VARCHAR2
                            , in_input_dscd     IN VARCHAR2
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                            ) IS
        /******************************************************************************
        NAME     : CREATE_XCP_CRP
        PURPOSE  : 예외법인 관리 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
	v_backup_ym                                                     VARCHAR2(6)                                         ; /**백업 보고년도 */
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                        
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        
        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_XCP_CRP';
            v_btch_prgm_nm:= '예외법인 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';
            v_backup_ym := '999906';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

           /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';
            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                out_msg    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            BEGIN
              SELECT A.RMND_BS_DT
                   , A.DDLG_ST_DT
                   , A.RPRT_CLSN_YN
               INTO
                     v_rmnd_bs_dt
                   , v_ddlg_st_dt
                   , v_rprt_clsn_yn
              FROM TB_GD_M_DDLG_BS A
              WHERE A.RPT_YM = in_rpt_ym
                AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
            
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  v_stts_cod := '20';
                  v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
              RAISE define_user_error;
            END;
            
            /**실사시작일자 전에 실행*/
            IF v_ddlg_st_dt <= TO_CHAR(SYSDATE, 'YYYYMMDD') THEN
                v_stts_cod := '21';
                v_rmks    := '실사시작일자 전에 실행 되어야 합니다.';
                RAISE define_user_error;
            END IF;

            BEGIN
                SELECT A.RMND_BS_DT
                     , A.DDLG_ST_DT
                     , A.RPRT_CLSN_YN
                 INTO
                       v_rmnd_bs_dt
                     , v_ddlg_st_dt
                     , v_rprt_clsn_yn
                FROM TB_GD_M_DDLG_BS A
                WHERE A.RPT_YM = in_rpt_ym
                  AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        v_stts_cod := '20';
                        v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
                        RAISE define_user_error;
            END;
            
            IF v_rprt_clsn_yn = 'Y' THEN
                v_stts_cod := '22';
                v_rmks    := '보고서마감를 하였습니다. 마감해지 후 배치를 실행하세요.';
                RAISE define_user_error;
            END IF;
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            

            /*-------------------------------------------------------------------------------------------------------------
            * [예외법인 백업 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            IF in_input_dscd = 'I' THEN
            
                v_btch_prgm_step := '1.02';
                v_btch_step_nm := '[예외법인 백업 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                DELETE FROM TB_GD_M_XCP_CRP
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                COMMIT;
		
                INSERT INTO TB_GD_M_XCP_CRP A (  RPT_YM
                                               , CUST_NO
                                               , CNTRY_CD
                                               , RPT_TRTY_DSCD
                                               , CUST_NM
                                               , FIN_YN
                                               , GOV_YN
                                               , LST_YN
                                               , NEW_YN
                                               , RPT_YN
                                               , RPT_REASON
                                               , DFN_YN
                                               , DDLG_BRCH_CD
                                               , PRC_BRCH_CD
                                               , PROCS_EMPNO
                                               , PROCS_DT
                                               , PROCS_TM
                                               , LST_ID
                                               , LST_DT
                                              )SELECT v_backup_ym                  AS RPT_YM
                                                     , A1.CUST_NO
                                                     , A1.CNTRY_CD
                                                     , A1.RPT_TRTY_DSCD
                                                     , A1.CUST_NM
                                                     , A1.FIN_YN
                                                     , A1.GOV_YN
                                                     , A1.LST_YN
                                                     , A1.NEW_YN
                                                     , A1.RPT_YN
                                                     , A1.RPT_REASON
                                                     , A1.DFN_YN
                                                     , A1.DDLG_BRCH_CD
                                                     , A1.PRC_BRCH_CD
                                                     , A1.PROCS_EMPNO
                                                     , A1.PROCS_DT
                                                     , A1.PROCS_TM
                                                     , A1.LST_ID
                                                     , A1.LST_DT
                                              FROM TB_GD_M_XCP_CRP A1
                                              WHERE A1.RPT_YM = in_rpt_ym
                                                AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                ;

                v_btch_cnt := NVL(SQL%ROWCOUNT,0);
            
                COMMIT;

                v_btch_prgm_step := '1.03';
                v_btch_step_nm := '[예외법인 백업 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
            END IF;

            /*-------------------------------------------------------------------------------------------------------------
            * [예외법인 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.04';
	    v_btch_step_nm := '[예외법인 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_XCP_CRP NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            v_btch_cnt := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[예외법인 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.05';
            v_btch_step_nm := '[예외법인 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            IF in_input_dscd = 'I' THEN

                /*-------------------------------------------------------------------------------------------------------------
                *[예외법인 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.06';
                v_btch_step_nm := '[예외법인 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_M_XCP_CRP A (  RPT_YM
                                               , CUST_NO
                                               , CNTRY_CD
                                               , RPT_TRTY_DSCD
                                               , CUST_NM
                                               , FIN_YN
                                               , GOV_YN
                                               , LST_YN
                                               , NEW_YN
                                               , RPT_YN
                                               , RPT_REASON
                                               , DFN_YN
                                               , DDLG_BRCH_CD
                                               , PRC_BRCH_CD
                                               , PROCS_EMPNO
                                               , PROCS_DT
                                               , PROCS_TM
                                               , LST_ID
                                               , LST_DT
                                              )
                                               SELECT C1.RPT_YM
                                                    , C1.CUST_NO
                                                    , C1.CNTRY_CD
                                                    , C1.RPT_TRTY_DSCD
                                                    , C1.CUST_NM
                                                    , C1.FIN_YN
                                                    , C1.GOV_YN
                                                    , C1.LST_YN
                                                    , C1.NEW_YN
                                                    , NVL(C2.RPT_YN, C1.RPT_YN)                                                                                 AS RPT_YN
                                                    , NVL(C2.RPT_REASON, C1.RPT_REASON)                                                                         AS RPT_REASON
                                                    , NVL(C2.DFN_YN, C1.DFN_YN)                                                                                 AS DFN_YN
                                                    , C1.DDLG_BRCH_CD
                                                    , C1.PRC_BRCH_CD
                                                    , C1.PROCS_EMPNO
                                                    , C1.PROCS_DT
                                                    , C1.PROCS_TM
                                                    , NVL(C2.LST_ID, C1.LST_ID)                                                                                 AS LST_ID
                                                    , NVL(C2.LST_DT, C1.LST_DT)                                                                                 AS LST_DT
                                               FROM (SELECT B1.RPT_YM
                                                          , B1.CUST_NO
                                                          , B1.CNTRY_CD
                                                          , B1.RPT_TRTY_DSCD
                                                          , B1.CUST_NM
                                                          , B1.FIN_YN
                                                          , B1.GOV_YN
                                                          , B1.LST_YN
                                                          , B1.NEW_YN
                                                          , CASE WHEN B1.FIN_YN = 'Y' OR B1.GOV_YN = 'Y' OR B1.LST_YN = 'Y' THEN 'Y'
                                                                 ELSE 'N'
                                                            END                                                                                                  AS RPT_YN
                                                          , NULL                                                                                                 AS RPT_REASON
                                                          , 'N'                                                                                                  AS DFN_YN
                                                          , B1.PRC_BRCH_CD                                                                                       AS DDLG_BRCH_CD
                                                          , B1.PRC_BRCH_CD
                                                          , 'BATCH1'                                                                                             AS PROCS_EMPNO
                                                          , TO_CHAR(SYSDATE, 'YYYYMMDD')                                                                         AS PROCS_DT
                                                          , TO_CHAR(SYSDATE, 'HH24MISS')                                                                         AS PROCS_TM
                                                          , 'BATCH1'                                                                                             AS LST_ID
                                                          , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                 AS LST_DT
                                                     FROM (SELECT 
                                                                  in_rpt_ym                                                                                      AS RPT_YM
                                                                , A1.CUST_NO
                                                                , A1.CNTRY_CD
                                                                , NVL(A2.RPT_TRTY_DSCD, '01')                                                                    AS RPT_TRTY_DSCD
                                                                , A1.LST_FLG                                                                                     AS LST_YN
                                                                , A1.CUST_NM
                                                                /**
                                                                , CASE WHEN (    SUBSTR(A1.BZR_NO, 4, 2) = '83'
                                                                             AND (   SUBSTR(A1.IDCS_TFB_CD, 1, 2) = '84'
                                                                                  OR SUBSTR(A1.IDCS_TFB_CD, 1, 3) = '863'
                                                                                 )
                                                                            ) 
                                                                            OR SUBSTR(A1.IDCS_TFB_CD, 1, 4) = '9990'  THEN 'Y'
                                                                        ELSE 'N'
                                                                  END AS GOV_YN
                                                                */
                                                                /*04:영리법인/05:비영리법인/06:금융기관/07:국가,지방단체/08:공공기관/09:임의단체/99:알수없음*/
                                                                , CASE WHEN  NVL(A1.IDCS_TFB_CD, '99')  IN ('06') THEN 'Y'
                                                                       ELSE 'N'
                                                                  END                                                                                            AS FIN_YN
                                                                , CASE WHEN  NVL(A1.IDCS_TFB_CD, '99')  IN ('07', '08') THEN 'Y'
                                                                       ELSE 'N'
                                                                  END                                                                                            AS GOV_YN
                                                                , ''                                                                                             AS NEW_YN
                                                                , A1.MG_BRCH_CD                                                                                  AS PRC_BRCH_CD
                                                           FROM TB_GD_M_CUST A1
                                                              , (SELECT S1.RPT_TRTY_DSCD
                                                                      , S1.CNTRY_CD                           
                                                                 FROM TB_GD_M_TRTY S1
                                                                 WHERE S1.USE_YN = 'Y'
                                                                ) A2
                                                           WHERE A1.CUST_KND IN ('2', '4')
                                                             AND A1.CNTRY_CD = A2.CNTRY_CD(+)
                                                             AND NVL(A2.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                                                          ) B1
                                                    ) C1
                                                  , CRS.TB_GD_M_XCP_CRP C2
                                               WHERE C1.RPT_YM = C2.RPT_YM(+)
                                                   AND C1.CUST_NO = C2.CUST_NO(+)
                ;
                
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                
                COMMIT;  
                
                /*-------------------------------------------------------------------------------------------------------------
                *[예외법인 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.07';
                v_btch_step_nm := '[예외법인 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
                
                DELETE FROM TB_GD_M_XCP_CRP
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                COMMIT;

                 /*-------------------------------------------------------------------------------------------------------------
                *[예외법인 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.08';
                v_btch_step_nm := '[예외법인 백업 삭제 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            END IF;

            /*-------------------------------------------------------------------------------------------------------------
            *[예외법인 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[예외법인 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt  := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
		v_btch_prgm_step := '9_END';
                v_rmks     := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
    END;

    PROCEDURE CREATE_SMPR_ASM(  in_rpt_ym        IN VARCHAR2
                             , in_rpt_trty_dscd  IN VARCHAR2
                             , in_input_dscd     IN VARCHAR2
                             , out_msg_cd        OUT VARCHAR2
                             , out_msg           OUT VARCHAR2
                             ) IS
        /******************************************************************************
        NAME     : CREATE_SMPR_ASM
        PURPOSE  : 동일인추정내역 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                        
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;

        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_SMPR_ASM';
            v_btch_prgm_nm:= '동일인추정내역 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


            /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';
            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                out_msg    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;

            IF TRIM(in_rpt_trty_dscd) != '01' THEN
                v_stts_cod := '14';
                v_rmks    := '동일인 생성은 FATCA로 실행 해주세요.';
                RAISE define_user_error;
            END IF;

            /*-------------------------------------------------------------------------------------------------------------
            *동일인추정내역 삭제 시작
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[동일인추정내역 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM TB_GD_L_SMPR_ASM
            ;
            
	    v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *동일인추정내역 삭제 완료
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
	    v_btch_step_nm := '[동일인추정내역 삭제 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            IF in_input_dscd = 'I' THEN

		/*-------------------------------------------------------------------------------------------------------------
                *[동일인추정내역 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.03';
	        v_btch_step_nm := '[동일인추정내역 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
		v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_L_SMPR_ASM NOLOGGING ( CUST_NO
                                                       , ZPCD
                                                       , MBLT_NO
                                                       , CUST_NM
                                                       , BIRTH_DT
                                                       , CP_NO
                                                       , FST_ID
                                                       , FST_DT
                                                       , LT_ID
                                                       , LT_DT
                                                       )
                                                       SELECT C1.CUST_NO
                                                             , C1.HOME_POST
                                                             , C1.MBL_NO
                                                             , C1.CUST_NM
                                                             , C1.BIRTH_DT
                                                             , C1.CP_NO
                                                             , 'BATCH1'                                           AS FST_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')               AS FST_DT
                                                             , 'BATCH1'                                           AS LT_ID
                                                             , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')               AS LT_DT 
                                                        FROM (SELECT B1.CUST_NO
                                                                   , B1.HOME_POST
                                                                   , B1.MBL_NO
                                                                   , B1.CUST_NM
                                                                   , B1.BIRTH_DT
                                                                   , NULL                                         AS CP_NO
                                                              FROM TB_GD_M_CUST B1
                                                                 , (SELECT A1.CUST_NM
                                                                         , A1.BIRTH_DT
                                                                         , COUNT(0) BIRTH_CNT
                                                                    FROM TB_GD_M_CUST A1
                                                                    WHERE A1.CUST_KND IN ('1', '3')
                                                                      AND A1.BIRTH_DT IS NOT NULL
                                                                    GROUP BY A1.CUST_NM, A1.BIRTH_DT
                                                                    HAVING COUNT(0) > 1
                                                                   ) B2
                                                                 , (SELECT A1.MBL_NO
                                                                         , COUNT(0) MBL_CNT
                                                                    FROM TB_GD_M_CUST A1
                                                                    WHERE A1.CUST_KND IN ('1', '3')
                                                                      AND A1.MBL_NO IS NOT NULL
                                                                    GROUP BY A1.MBL_NO
                                                                    HAVING COUNT(0) > 1
                                                                   ) B3
                                                                 , (SELECT A1.HOME_ADDR || A1.HOME_DTL_ADDR AS HOME_ADDR
                                                                         , COUNT(0) ADDR_CNT
                                                                    FROM TB_GD_M_CUST A1
                                                                    WHERE A1.CUST_KND IN ('1', '3')
                                                                      AND A1.HOME_ADDR IS NOT NULL
                                                                      AND A1.HOME_DTL_ADDR IS NOT NULL
                                                                    GROUP BY A1.HOME_ADDR || A1.HOME_DTL_ADDR
                                                                    HAVING COUNT(0) > 1
                                                                   ) B4
                                                              WHERE B1.CUST_NM = B2.CUST_NM(+)
                                                                AND B1.BIRTH_DT = B2.BIRTH_DT(+)
                                                                AND B1.MBL_NO = B3.MBL_NO(+)
                                                                AND B1.HOME_ADDR || B1.HOME_DTL_ADDR = B4.HOME_ADDR(+)
                                                                AND B1.CUST_KND IN ('1', '3')
                                                                AND (   NVL(B2.BIRTH_CNT, 0) > 0
                                                                     OR NVL(B3.MBL_CNT, 0) > 0
                                                                     OR NVL(B4.ADDR_CNT, 0) > 0
                                                                    )
                                                              UNION ALL
                                                              SELECT B1.CUST_NO
                                                                   , NULL                                         AS HOME_POST
                                                                   , NULL                                         AS MBL_NO 
                                                                   , B1.CUST_NM
                                                                   , NULL                                         AS BIRTH_DT
                                                                   , B1.CP_NO                                     AS CP_NO
                                                              FROM TB_GD_M_CUST B1
                                                                 , (SELECT A1.CP_NO
                                                                    FROM TB_GD_M_CUST A1
                                                                    WHERE A1.CUST_KND IN ('2', '4')
                                                                      AND A1.CP_NO IS NOT NULL
                                                                    GROUP BY A1.CP_NO
                                                                    HAVING COUNT(0) > 1
                                                                   ) B2
                                                              WHERE B1.CP_NO = B2.CP_NO
                                                                AND B1.CUST_KND IN ('2', '4')
                                                             ) C1
                ;

                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                
		COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                *[동일인추정내역 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
	        v_btch_step_nm := '[동일인추정내역 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            END IF;

           /*-------------------------------------------------------------------------------------------------------------
            *[동일인추정내역 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[동일인추정내역 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
		v_btch_prgm_step := '9_END';
                v_rmks     := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
    END;

    PROCEDURE CREATE_SMPR_CUST( in_rpt_ym         IN VARCHAR2
                              , in_rpt_trty_dscd  IN VARCHAR2
                              , in_input_dscd     IN VARCHAR2
                              , out_msg_cd        OUT VARCHAR2
                              , out_msg           OUT VARCHAR2
                              ) IS
      /******************************************************************************
      NAME     : CREATE_SMPR_CUST
      PURPOSE  : 동일인고객기본 배치
      REVISIONS:
      Ver        Date        Author           Description
      ---------  ----------  ---------------  ------------------------------------
      1.0        2016-07-19                   1. Created this procedure.
      
      NOTES:
      ******************************************************************************/
    
      /**예외 이름 선언*/
      define_user_error EXCEPTION;
      
      /**실가시기본관리 테이블 변수*/
      v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
      v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
      v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                      
      v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
      
    
      BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_SMPR_CUST';
            v_btch_prgm_nm:= '동일인고객기본 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';

            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;

            
            BEGIN
                SELECT A.RMND_BS_DT
                     , A.DDLG_ST_DT
                     , A.RPRT_CLSN_YN
                 INTO
                       v_rmnd_bs_dt
                     , v_ddlg_st_dt
                     , v_rprt_clsn_yn
                FROM TB_GD_M_DDLG_BS A
                WHERE A.RPT_YM = in_rpt_ym
                  AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        v_stts_cod := '20';
                        v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
                        RAISE define_user_error;
            END;
	  
            /**실사시작일자 전에 실행*/
            IF v_ddlg_st_dt <= TO_CHAR(SYSDATE, 'YYYYMMDD') THEN
                v_stts_cod := '21';
                v_rmks    := '실사대상기본 배치는 실사시작일자 전에 실행 되어야 합니다.';
                RAISE define_user_error;
            END IF;
            
            IF v_rprt_clsn_yn = 'Y' THEN
                v_stts_cod := '22';
                v_rmks    := '보고서마감를 하였습니다. 마감해지 후 배치를 실행하세요.';
                RAISE define_user_error;
            END IF;
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            


            /*-------------------------------------------------------------------------------------------------------------
            * [동일인고객기본 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[동일인고객기본 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_SMPR_CUST NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);         
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[동일인고객기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
            v_btch_step_nm := '[동일인고객기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            IF in_input_dscd = 'I' THEN
		/*-------------------------------------------------------------------------------------------------------------
                * [동일인고객기본 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.03';
	        v_btch_step_nm := '[동일인고객기본 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt  := 0; 
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                INSERT INTO TB_GD_M_SMPR_CUST A ( CUST_NO
                                                  , RPT_YM
                                                  , RPT_TRTY_DSCD
                                                  , CNTRY_CD
                                                  , BS_CUST_NO
                                                  , CUST_NM
                                                  , CUST_ENG_NM
                                                  , BIRTH_DT
                                                  , CP_NO
                                                  , BZR_NO
                                                  , MG_BRCH_CD
                                                  , CUST_KIND
                                                  , FST_ID
                                                  , FST_DT
                                                  , LT_ID
                                                  , LT_DT
                                                  )SELECT A1.CUST_NO
                                                        , in_rpt_ym                                                                                            AS RPT_YM
                                                        , in_rpt_trty_dscd                                                                                     AS RPT_TRTY_DSCD
                                                        , A2.CNTRY_CD
                                                        , A1.BS_CUST_NO
                                                        , A2.CUST_NM
                                                        , A2.CUST_ENG_NM
                                                        , A2.BIRTH_DT
                                                        , A2.CP_NO
                                                        , A2.BZR_NO
                                                        , A2.MG_BRCH_CD
                                                        , A2.CUST_KND
                                                        , 'BATCH1'                                                                                             AS FST_ID
                                                        , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                 AS FST_DT                                               
                                                        , 'BATCH1'                                                                                             AS LT_ID
                                                        , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                                 AS LT_DT
                                                   FROM (SELECT DISTINCT S1.CUST_NO
                                                              , S1.BS_CUST_NO 
                                                         FROM TB_GD_M_SMPR S1
                                                         WHERE S1.APRV_YN = 'Y'
                                                        ) A1
                                                      , TB_GD_M_CUST A2
                                                      , (SELECT S1.CNTRY_CD
                                                              , S1.RPT_TRTY_DSCD
                                                         FROM TB_GD_M_TRTY S1
                                                         WHERE S1.USE_YN = 'Y'
                                                        ) A3
                                                   WHERE A1.CUST_NO = A2.CUST_NO
                                                     AND A2.CNTRY_CD = A3.CNTRY_CD(+)      
                                                     AND NVL(A3.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                    
                ;
                  
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);         
                COMMIT;

		/*-------------------------------------------------------------------------------------------------------------
                * [동일인고객기본 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
	        v_btch_step_nm := '[동일인고객기본 생성 종료]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


            END IF;

            /*-------------------------------------------------------------------------------------------------------------
            *[동일인고객기본 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[동일인고객기본 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt  := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
		v_btch_prgm_step := '9_END';
                v_rmks     := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
    END;

    PROCEDURE CREATE_M_DDLG( in_rpt_ym   IN VARCHAR2
                            , in_rpt_trty_dscd  IN VARCHAR2
                            , in_input_dscd     IN VARCHAR2
                            , out_msg_cd        OUT VARCHAR2
                            , out_msg           OUT VARCHAR2
                            ) IS
        /******************************************************************************
        NAME     : CREATE_M_DDLG
        PURPOSE  : 실사대상기본 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        /**실가시기본관리 테이블 변수*/
        v_backup_ym                                                      VARCHAR2(6)                                         ; /**실사기본 백업 보고년도 */
        v_before_rpt_ym                                                 TB_GD_M_DDLG_BS.RPT_YM%TYPE                         ;
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
        v_crcd                                                          TB_GD_M_DDLG_BS.CRCD%TYPE                           ;
        v_bs_exrt                                                       TB_GD_M_DDLG_BS.BS_EXRT%TYPE                        ;
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        v_trty_cnt                                                      NUMBER(2)                          DEFAULT  0       ;
        v_ddlg_view                                                     TB_GD_M_DDLG%ROWTYPE                                ;
        v_due_rpt_yn                                                    VARCHAR(1)                         DEFAULT  'N'     ;

       /**개인 이전 보고대상 고객*/
        CURSOR cur_rpt_cust IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO
                 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS 
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO
                       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD          
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y' 
                                   OR F1.CUST_KND_EXISTS = 'Y'
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS  
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E3.ACT_EVL_RMND
                             , E3.INT_ERN_AMT
                             , E3.DVD_ERN_AMT
                             , E3.ETC_ERN_AMT
                             , E3.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E3.ACT_EVL_FRCR_RMND
                             , E3.INT_ERN_FRCR_AMT
                             , E3.DVD_ERN_FRCR_AMT
                             , E3.ETC_ERN_FRCR_AMT
                             , E3.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , CASE WHEN E3.ACT_EVL_FRCR_RMND > 1000000 THEN '2'
                                    ELSE E2.ACT_AMT_DSCD
                               END                                                                             AS ACT_AMT_DSCD
                             , CASE WHEN E3.ACT_EVL_FRCR_RMND > 1000000 THEN '1'
                                    ELSE E2.DCM_CNFM_DSCD
                               END                                                                             AS DCM_CNFM_DSCD
                             , CASE WHEN E3.ACT_EVL_FRCR_RMND > 1000000 THEN '1'
                                    ELSE E2.CUST_RTL_OPNN_DSCD
                               END                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS
                             , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS                        
			     , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('3') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                           
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                                                                               
                             , CASE WHEN E7.CUST_NO IS NOT NULL AND NVL(E7.NOT_LIVE_YN, 'N') = 'Y' THEN 'Y'                           
                                    ELSE 'N'                                                           
                               END                                                                             AS FOR_DUE_EXISTS               /**외국인 본인확인서제출여부*/                                                                               
                             , 'N'                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , 'N'                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , CRS.TB_GD_M_DDLG E2
                           , (SELECT B1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                         , A1.CUST_NO                                   AS BS_CUST_NO        
                                    FROM CRS.TB_GD_M_CUST A1
                                       , (SELECT CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A2
                                    WHERE A1.CUST_NO = A2.CUST_NO(+)
                                      AND A1.CUST_KND IN ('1', '3')
                                      AND A2.CUST_NO IS NULL          
                                    UNION ALL
                                    SELECT A1.CUST_NO
                                         , A1.BS_CUST_NO    
                                    FROM (SELECT CUST_NO
                                               , BS_CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A1
                                       , CRS.TB_GD_M_CUST A2
                                    WHERE A1.CUST_NO = A2.CUST_NO
                                      AND A2.CUST_KND IN ('1', '3')
                                   ) B1
                                 , CRS.TB_GD_D_ACT B2
                                 , CRS.TB_GD_MAT_PRD B3
                              WHERE B2.RPT_YM = in_rpt_ym
                                AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                AND B1.CUST_NO = B2.CUST_NO
                                AND B2.RPT_YM = B3.RPT_YM
                                AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                AND B2.LGRTP_CD = B3.LGRTP_CD
                                AND B2.MIDTP_CD = B3.MIDTP_CD
                                AND B2.SMTP_CD = B3.SMTP_CD
                                AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                AND B2.PRD_DSCD = B3.PRD_DSCD
                                AND B3.RPT_YN = 'Y'                                                                      
                                GROUP BY B1.BS_CUST_NO
                             ) E3
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym              
                             ) E6
                           , CRS.TB_MAT_CUST_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM CRS.TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                        WHERE E2.RPT_YM = v_before_rpt_ym 
                          AND E1.CUST_NO = E2.CUST_NO
                          AND E1.CUST_NO = E3.BS_CUST_NO
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND E1.CUST_KND IN ('1', '3')
                          AND NVL(E5.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                          AND E2.RPT_OBJ_DSCD IN ('01', '02')                                 /**전년도 비협조 또는 보고대상자 */
                       ) F1
                 ) G1
            ;

        /**개인 기존고객 중 고액*/
        CURSOR cur_height_cust IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO
                 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO
                       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E2.ACT_EVL_RMND
                             , E2.INT_ERN_AMT
                             , E2.DVD_ERN_AMT
                             , E2.ETC_ERN_AMT
                             , E2.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E2.ACT_EVL_FRCR_RMND
                             , E2.INT_ERN_FRCR_AMT
                             , E2.DVD_ERN_FRCR_AMT
                             , E2.ETC_ERN_FRCR_AMT
                             , E2.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '2'                                                                             AS ACT_AMT_DSCD
                             , '1'                                                                             AS DCM_CNFM_DSCD
                             , '1'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS                             
			     , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS   
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('3') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                           
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                                                                               
                             , CASE WHEN E7.CUST_NO IS NOT NULL AND NVL(E7.NOT_LIVE_YN, 'N') = 'Y' THEN 'Y'                           
                                    ELSE 'N'                                                           
                               END                                                                             AS FOR_DUE_EXISTS               /**외국인 본인확인서제출여부*/
                             , 'N'                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , 'N'                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , (SELECT B1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                         , A1.CUST_NO                                   AS BS_CUST_NO        
                                    FROM CRS.TB_GD_M_CUST A1
                                       , (SELECT CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A2
                                    WHERE A1.CUST_NO = A2.CUST_NO(+)
                                      AND A1.CUST_KND IN ('1', '3')
                                      AND A2.CUST_NO IS NULL          
                                    UNION ALL
                                    SELECT A1.CUST_NO
                                         , A1.BS_CUST_NO    
                                    FROM (SELECT CUST_NO
                                               , BS_CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A1
                                       , CRS.TB_GD_M_CUST A2
                                    WHERE A1.CUST_NO = A2.CUST_NO
                                      AND A2.CUST_KND IN ('1', '3')
                                   ) B1
                                 , CRS.TB_GD_D_ACT B2
                                 , CRS.TB_GD_MAT_PRD B3
                              WHERE B2.RPT_YM = in_rpt_ym
                                AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                AND B1.CUST_NO = B2.CUST_NO
                                AND B2.RPT_YM = B3.RPT_YM
                                AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                AND B2.LGRTP_CD = B3.LGRTP_CD
                                AND B2.MIDTP_CD = B3.MIDTP_CD
                                AND B2.SMTP_CD = B3.SMTP_CD
                                AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                AND B2.PRD_DSCD = B3.PRD_DSCD
                                AND B3.RPT_YN = 'Y'                                                                      
                                GROUP BY B1.BS_CUST_NO
                             ) E2
                           , CRS.TB_GD_D_DDLG_BS E4
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym 
                             ) E6
                           , TB_MAT_CUST_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                        WHERE E4.RPT_YM = in_rpt_ym
                          AND E4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND E1.CUST_NO = E2.BS_CUST_NO                          
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)                       
                          AND E4.RPT_TRTY_DSCD = NVL(E5.RPT_TRTY_DSCD, '01')
                          AND E1.CUST_KND IN ('1', '3')
                          AND E1.NW_PRX_YN = 'N'
                          AND E4.BS_AMT_LCLCD = '01'
                          AND E4.BS_AMT_SCLCD = '02'
                          AND E2.ACT_EVL_FRCR_RMND > E4.TRTY_BS_AMT
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                  FROM CRS.TB_GD_M_DDLG A1
                                                  WHERE RPT_YM = v_before_rpt_ym
                                                  AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                                )                                                          /**전년도 비협조 또는 보고대상자는 이전에 저장을 해서 제외 */
                       ) F1
                  ) G1
            ; 
        
        /**개인 기존고객 중 소액*/
        CURSOR cur_small_cust IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO                 
		 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO                       
		       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.CNTRY_CD_EXISTS = 'Y' 
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E2.ACT_EVL_RMND
                             , E2.INT_ERN_AMT
                             , E2.DVD_ERN_AMT
                             , E2.ETC_ERN_AMT
                             , E2.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E2.ACT_EVL_FRCR_RMND
                             , E2.INT_ERN_FRCR_AMT
                             , E2.DVD_ERN_FRCR_AMT
                             , E2.ETC_ERN_FRCR_AMT
                             , E2.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '1'                                                                             AS ACT_AMT_DSCD
                             , '0'                                                                             AS DCM_CNFM_DSCD
                             , '0'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS                             
			     , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS   
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('3') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                           
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL AND NVL(E7.NOT_LIVE_YN, 'N') = 'Y' THEN 'Y'                           
                                    ELSE 'N'                                                           
                               END                                                                             AS FOR_DUE_EXISTS               /**외국인 본인확인서제출여부*/
                             , 'N'                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , 'N'                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , (SELECT D1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                                      AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                                       AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                                       AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                                       AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                                  AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                                 AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                                  AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                                  AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                                  AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                             AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT C1.BS_CUST_NO
                                         , C1.ACT_EVL_RMND
                                         , C1.INT_ERN_AMT
                                         , C1.DVD_ERN_AMT
                                         , C1.ETC_ERN_AMT
                                         , C1.ASST_SLN_RDP_AMT
                                         , C1.ACT_EVL_FRCR_RMND
                                         , C1.INT_ERN_FRCR_AMT
                                         , C1.DVD_ERN_FRCR_AMT
                                         , C1.ETC_ERN_FRCR_AMT
                                         , C1.ASST_SLN_RDP_FRCR_AMT
                                    FROM (SELECT B1.BS_CUST_NO
                                               , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                               , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                               , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                               , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                               , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                               , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                               , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                               , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                               , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                               , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                                          FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                                     , A1.CUST_NO                                   AS BS_CUST_NO        
                                                FROM CRS.TB_GD_M_CUST A1
                                                   , (SELECT CUST_NO
                                                      FROM CRS.TB_GD_M_SMPR_CUST
                                                      WHERE RPT_YM = in_rpt_ym
                                                      AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                     ) A2
                                                WHERE A1.CUST_NO = A2.CUST_NO(+)
                                                  AND A1.CUST_KND IN ('1', '3')
                                                  AND A2.CUST_NO IS NULL          
                                                UNION ALL
                                                SELECT A1.CUST_NO
                                                     , A1.BS_CUST_NO    
                                                FROM (SELECT CUST_NO
                                                           , BS_CUST_NO
                                                      FROM CRS.TB_GD_M_SMPR_CUST
                                                      WHERE RPT_YM = in_rpt_ym
                                                        AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                     ) A1
                                                   , CRS.TB_GD_M_CUST A2
                                                WHERE A1.CUST_NO = A2.CUST_NO
                                                  AND A2.CUST_KND IN ('1', '3')
                                               ) B1
                                             , CRS.TB_GD_D_ACT B2
                                             , CRS.TB_GD_MAT_PRD B3
                                          WHERE B2.RPT_YM = in_rpt_ym
                                            AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                            AND B1.CUST_NO = B2.CUST_NO
                                            AND B2.RPT_YM = B3.RPT_YM
                                            AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                            AND B2.LGRTP_CD = B3.LGRTP_CD
                                            AND B2.MIDTP_CD = B3.MIDTP_CD
                                            AND B2.SMTP_CD = B3.SMTP_CD
                                            AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                            AND B2.PRD_DSCD = B3.PRD_DSCD
                                            AND B3.ACT_DSCD = '01'                                                                               /*예금계좌*/
                                            AND B3.RPT_YN = 'Y'                                                                      
                                          GROUP BY B1.BS_CUST_NO
                                         ) C1
                                       , CRS.TB_GD_D_DDLG_BS C2
                                    WHERE RPT_YM = in_rpt_ym
                                      AND C2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                      AND C2.BS_AMT_LCLCD = '02'
                                      AND C2.BS_AMT_SCLCD = '01'
                                      AND C1.ACT_EVL_FRCR_RMND > CASE WHEN in_rpt_trty_dscd != '01' AND C2.TRTY_BS_AMT = 0 THEN -1 ELSE C2.TRTY_BS_AMT END /**미국을 제외 나머지 국가는 5만불 이상 이기 때문에 -1보다 크다 조건을 넣음*/
                                    UNION ALL
                                    SELECT B1.BS_CUST_NO
                                         , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                         , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                         , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                         , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                         , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                         , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                         , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                         , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                         , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                         , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                                    FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                               , A1.CUST_NO                                   AS BS_CUST_NO        
                                          FROM CRS.TB_GD_M_CUST A1
                                             , (SELECT CUST_NO
                                                FROM CRS.TB_GD_M_SMPR_CUST
                                                WHERE RPT_YM = in_rpt_ym
                                                AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                               ) A2
                                          WHERE A1.CUST_NO = A2.CUST_NO(+)
                                            AND A1.CUST_KND IN ('1', '3')
                                            AND A2.CUST_NO IS NULL          
                                          UNION ALL
                                          SELECT A1.CUST_NO
                                               , A1.BS_CUST_NO    
                                          FROM (SELECT CUST_NO
                                                     , BS_CUST_NO
                                                FROM CRS.TB_GD_M_SMPR_CUST
                                                WHERE RPT_YM = in_rpt_ym
                                                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                               ) A1
                                             , CRS.TB_GD_M_CUST A2
                                          WHERE A1.CUST_NO = A2.CUST_NO
                                            AND A2.CUST_KND IN ('1', '3')
                                         ) B1
                                       , CRS.TB_GD_D_ACT B2
                                       , CRS.TB_GD_MAT_PRD B3
                                    WHERE B2.RPT_YM = in_rpt_ym
                                      AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                      AND B1.CUST_NO = B2.CUST_NO
                                      AND B2.RPT_YM = B3.RPT_YM
                                      AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                      AND B2.LGRTP_CD = B3.LGRTP_CD
                                      AND B2.MIDTP_CD = B3.MIDTP_CD
                                      AND B2.SMTP_CD = B3.SMTP_CD
                                      AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                      AND B2.PRD_DSCD = B3.PRD_DSCD
                                      AND B3.ACT_DSCD != '01'                                                                               /*예금계좌 제외*/
                                      AND B3.RPT_YN = 'Y'                                                                      
                                    GROUP BY B1.BS_CUST_NO
                                   ) D1
                              GROUP BY D1.BS_CUST_NO
                             ) E2
                           , CRS.TB_GD_D_DDLG_BS E4
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym 
                             ) E6
                           , TB_MAT_CUST_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                        WHERE E4.RPT_YM = in_rpt_ym
                          AND E4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND E1.CUST_NO = E2.BS_CUST_NO
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND E4.RPT_TRTY_DSCD = NVL(E5.RPT_TRTY_DSCD, '01')
                          AND E1.CUST_KND IN ('1', '3')
                          AND E1.NW_PRX_YN = 'N'
                          AND E4.BS_AMT_LCLCD = '01'
                          AND E4.BS_AMT_SCLCD = '01'
                          AND E2.ACT_EVL_FRCR_RMND > CASE WHEN in_rpt_trty_dscd != '01' AND E4.TRTY_BS_AMT = 0 THEN -1 ELSE E4.TRTY_BS_AMT END /**미국을 제외 나머지 국가는 100만불 이하 이기 때문에 -1보다 크다 조건을 넣음*/
                          AND E2.ACT_EVL_FRCR_RMND < 1000000
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                  FROM CRS.TB_GD_M_DDLG A1
                                                  WHERE RPT_YM = v_before_rpt_ym
                                                    AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                                 )                                                          /**전년도 비협조 또는 보고대상자는 이전에 저장을 해서 제외 */
                       ) F1
                  ) G1
            WHERE G1.CBC_CNFM_DSCD = 'Y'
            ;

        /**개인 신규 고객*/
        CURSOR cur_new_cust IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO                 
		 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS 
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO                       
		       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS 
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E2.ACT_EVL_RMND
                             , E2.INT_ERN_AMT
                             , E2.DVD_ERN_AMT
                             , E2.ETC_ERN_AMT
                             , E2.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E2.ACT_EVL_FRCR_RMND
                             , E2.INT_ERN_FRCR_AMT
                             , E2.DVD_ERN_FRCR_AMT
                             , E2.ETC_ERN_FRCR_AMT
                             , E2.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '0'                                                                             AS ACT_AMT_DSCD
                             , '0'                                                                             AS DCM_CNFM_DSCD
                             , '0'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS
                             , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS                         
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('3') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                            , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                               
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL AND NVL(E7.NOT_LIVE_YN, 'N') = 'Y' THEN 'Y'                           
                                    ELSE 'N'                                                           
                               END                                                                             AS FOR_DUE_EXISTS               /**외국인 본인확인서제출여부*/
                             , 'N'                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , 'N'                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , (SELECT D1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                                      AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                                       AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                                       AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                                       AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                                  AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                                 AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                                  AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                                  AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                                  AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                             AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT C1.BS_CUST_NO
                                         , C1.ACT_EVL_RMND
                                         , C1.INT_ERN_AMT
                                         , C1.DVD_ERN_AMT
                                         , C1.ETC_ERN_AMT
                                         , C1.ASST_SLN_RDP_AMT
                                         , C1.ACT_EVL_FRCR_RMND
                                         , C1.INT_ERN_FRCR_AMT
                                         , C1.DVD_ERN_FRCR_AMT
                                         , C1.ETC_ERN_FRCR_AMT
                                         , C1.ASST_SLN_RDP_FRCR_AMT
                                    FROM (SELECT B1.BS_CUST_NO
                                               , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                               , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                               , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                               , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                               , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                               , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                               , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                               , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                               , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                               , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                                          FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                                     , A1.CUST_NO                                   AS BS_CUST_NO        
                                                FROM CRS.TB_GD_M_CUST A1
                                                   , (SELECT CUST_NO
                                                      FROM CRS.TB_GD_M_SMPR_CUST
                                                      WHERE RPT_YM = in_rpt_ym
                                                      AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                     ) A2
                                                WHERE A1.CUST_NO = A2.CUST_NO(+)
                                                  AND A1.CUST_KND IN ('1', '3')
                                                  AND A2.CUST_NO IS NULL          
                                                UNION ALL
                                                SELECT A1.CUST_NO
                                                     , A1.BS_CUST_NO    
                                                FROM (SELECT CUST_NO
                                                           , BS_CUST_NO
                                                      FROM CRS.TB_GD_M_SMPR_CUST
                                                      WHERE RPT_YM = in_rpt_ym
                                                        AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                     ) A1
                                                   , CRS.TB_GD_M_CUST A2
                                                WHERE A1.CUST_NO = A2.CUST_NO
                                                  AND A2.CUST_KND IN ('1', '3')
                                               ) B1
                                             , CRS.TB_GD_D_ACT B2
                                             , CRS.TB_GD_MAT_PRD B3
                                          WHERE B2.RPT_YM = in_rpt_ym
                                            AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                            AND B1.CUST_NO = B2.CUST_NO
                                            AND B2.RPT_YM = B3.RPT_YM
                                            AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                            AND B2.LGRTP_CD = B3.LGRTP_CD
                                            AND B2.MIDTP_CD = B3.MIDTP_CD
                                            AND B2.SMTP_CD = B3.SMTP_CD
                                            AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                            AND B2.PRD_DSCD = B3.PRD_DSCD
                                            AND B3.ACT_DSCD = '01'                                                                               /*예금계좌*/
                                            AND B3.RPT_YN = 'Y'                                                                      
                                          GROUP BY B1.BS_CUST_NO
                                         ) C1
                                       , CRS.TB_GD_D_DDLG_BS C2
                                    WHERE RPT_YM = in_rpt_ym
                                      AND C2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                      AND C2.BS_AMT_LCLCD = '02'
                                      AND C2.BS_AMT_SCLCD = '02'
                                      AND C1.ACT_EVL_FRCR_RMND > CASE WHEN in_rpt_trty_dscd != '01' AND C2.TRTY_BS_AMT = 0 THEN -1 ELSE C2.TRTY_BS_AMT END /**미국을 제외 나머지 국가는 5만불 이상 이기 때문에 -1보다 크다 조건을 넣음*/
                                    UNION ALL
                                    SELECT B1.BS_CUST_NO
                                         , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                         , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                         , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                         , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                         , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                         , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                         , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                         , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                         , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                         , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                                    FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                               , A1.CUST_NO                                   AS BS_CUST_NO        
                                          FROM CRS.TB_GD_M_CUST A1
                                             , (SELECT CUST_NO
                                                FROM CRS.TB_GD_M_SMPR_CUST
                                                WHERE RPT_YM = in_rpt_ym
                                                AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                               ) A2
                                          WHERE A1.CUST_NO = A2.CUST_NO(+)
                                            AND A1.CUST_KND IN ('1', '3')
                                            AND A2.CUST_NO IS NULL          
                                          UNION ALL
                                          SELECT A1.CUST_NO
                                               , A1.BS_CUST_NO    
                                          FROM (SELECT CUST_NO
                                                     , BS_CUST_NO
                                                FROM CRS.TB_GD_M_SMPR_CUST
                                                WHERE RPT_YM = in_rpt_ym
                                                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                               ) A1
                                             , CRS.TB_GD_M_CUST A2
                                          WHERE A1.CUST_NO = A2.CUST_NO
                                            AND A2.CUST_KND IN ('1', '3')
                                         ) B1
                                       , CRS.TB_GD_D_ACT B2
                                       , CRS.TB_GD_MAT_PRD B3
                                    WHERE B2.RPT_YM = in_rpt_ym
                                      AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                      AND B1.CUST_NO = B2.CUST_NO
                                      AND B2.RPT_YM = B3.RPT_YM
                                      AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                      AND B2.LGRTP_CD = B3.LGRTP_CD
                                      AND B2.MIDTP_CD = B3.MIDTP_CD
                                      AND B2.SMTP_CD = B3.SMTP_CD
                                      AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                      AND B2.PRD_DSCD = B3.PRD_DSCD
                                      AND B3.ACT_DSCD != '01'                                                                               /*예금계좌 제외*/
                                      AND B3.RPT_YN = 'Y'                                                                      
                                    GROUP BY B1.BS_CUST_NO
                                   ) D1
                              GROUP BY D1.BS_CUST_NO
                             ) E2
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym 
                             ) E6
                           , TB_MAT_CUST_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                        WHERE E1.CUST_NO = E2.BS_CUST_NO
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND NVL(E5.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                          AND E1.CUST_KND IN ('1', '3')
                          AND E1.NW_PRX_YN = 'Y'
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                 FROM CRS.TB_GD_M_DDLG A1
                                                 WHERE RPT_YM = v_before_rpt_ym
                                                   AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                                 )                                                          /**전년도 비협조 또는 보고대상자는 이전에 저장을 해서 제외 */
                       ) F1
                  ) G1
            WHERE G1.CBC_CNFM_DSCD = 'Y'
            ;
            
        /**법인 이전 보고 대상*/
        CURSOR cur_rpt_corp IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO
                 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS 
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO                       
		       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E3.ACT_EVL_RMND
                             , E3.INT_ERN_AMT
                             , E3.DVD_ERN_AMT
                             , E3.ETC_ERN_AMT
                             , E3.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E3.ACT_EVL_FRCR_RMND
                             , E3.INT_ERN_FRCR_AMT
                             , E3.DVD_ERN_FRCR_AMT
                             , E3.ETC_ERN_FRCR_AMT
                             , E3.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '0'                                                                             AS ACT_AMT_DSCD
                             , '0'                                                                             AS DCM_CNFM_DSCD
                             , '0'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS
                             , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS   
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS       /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS      /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS    /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_DUE_EXISTS       /**본인확인서제출여부*/
                             , E10.FOR_DUE_EXISTS                                                                                       /**외국인 본인확인서제출여부*/
                             , CASE WHEN E1.LST_FLG IS NULL THEN 'M'
                                    WHEN E1.LST_FLG = 'N'   THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , CASE WHEN E1.BIRTH_DT IS NULL THEN 'M'
                                    WHEN E1.BIRTH_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD'), -24), 'YYYYMMDD') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , CRS.TB_GD_M_DDLG E2
                           , (SELECT B1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                         , A1.CUST_NO                                   AS BS_CUST_NO        
                                    FROM CRS.TB_GD_M_CUST A1
                                       , (SELECT CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A2
                                    WHERE A1.CUST_NO = A2.CUST_NO(+)
                                      AND A1.CUST_KND IN ('2', '4')
                                      AND A2.CUST_NO IS NULL          
                                    UNION ALL
                                    SELECT A1.CUST_NO
                                         , A1.BS_CUST_NO    
                                    FROM (SELECT CUST_NO
                                               , BS_CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A1
                                       , CRS.TB_GD_M_CUST A2
                                    WHERE A1.CUST_NO = A2.CUST_NO
                                      AND A2.CUST_KND IN ('2', '4')
                                   ) B1
                                 , CRS.TB_GD_D_ACT B2
                                 , CRS.TB_GD_MAT_PRD B3
                              WHERE B2.RPT_YM = in_rpt_ym
                                AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                AND B1.CUST_NO = B2.CUST_NO
                                AND B2.RPT_YM = B3.RPT_YM
                                AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                AND B2.LGRTP_CD = B3.LGRTP_CD
                                AND B2.MIDTP_CD = B3.MIDTP_CD
                                AND B2.SMTP_CD = B3.SMTP_CD
                                AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                AND B2.PRD_DSCD = B3.PRD_DSCD
                                AND B3.RPT_YN = 'Y'                                                                      
                                GROUP BY B1.BS_CUST_NO
                             ) E3
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym             
                             ) E6
                           , CRS.TB_MAT_REPRS_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM CRS.TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                           , (SELECT A1.CUST_NO
                                   , DECODE(COUNT(0), 0, 'N', 'Y')                        AS FOR_DUE_EXISTS
                              FROM TB_MAT_CNTRY_DUE A1
                              WHERE TAX_CNTRY_CD != 'KR'
                              GROUP BY A1.CUST_NO
                             ) E10
                        WHERE E2.RPT_YM = v_before_rpt_ym 
                          AND E1.CUST_NO = E2.CUST_NO
                          AND E1.CUST_NO = E3.BS_CUST_NO
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND E1.CUST_NO = E10.CUST_NO(+)
                          AND E1.CUST_KND IN ('2', '4')
                          AND NVL(E5.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                          AND E2.RPT_OBJ_DSCD IN ('01', '02')                                 /**전년도 비협조 또는 보고대상자 */
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                 FROM CRS.TB_GD_M_XCP_CRP A1
                                                 WHERE A1.RPT_YM = in_rpt_ym
                                                   AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                   AND A1.RPT_YN = 'Y'
                                                   AND A1.DFN_YN  = 'Y'
                                                 )                                                     /*예외법인 제외*/  
                       ) F1
                 ) G1
            ;

        /**법인 기존 고객*/
        CURSOR cur_pre_corp IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO                 
		 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO                       
		       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E2.ACT_EVL_RMND
                             , E2.INT_ERN_AMT
                             , E2.DVD_ERN_AMT
                             , E2.ETC_ERN_AMT
                             , E2.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E2.ACT_EVL_FRCR_RMND
                             , E2.INT_ERN_FRCR_AMT
                             , E2.DVD_ERN_FRCR_AMT
                             , E2.ETC_ERN_FRCR_AMT
                             , E2.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '0'                                                                             AS ACT_AMT_DSCD
                             , '0'                                                                             AS DCM_CNFM_DSCD
                             , '0'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS
                             , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS   
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                           
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                             , E10.FOR_DUE_EXISTS                                                                                              /**외국인 본인확인서제출여부*/
                             , CASE WHEN E1.LST_FLG IS NULL THEN 'M'
                                    WHEN E1.LST_FLG = 'N'   THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , CASE WHEN E1.BIRTH_DT IS NULL THEN 'M'
                                    WHEN E1.BIRTH_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD'), -24), 'YYYYMMDD') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/    
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , (SELECT B1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                         , A1.CUST_NO                                   AS BS_CUST_NO        
                                    FROM CRS.TB_GD_M_CUST A1
                                       , (SELECT CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A2
                                    WHERE A1.CUST_NO = A2.CUST_NO(+)
                                      AND A1.CUST_KND IN ('2', '4')
                                      AND A2.CUST_NO IS NULL          
                                    UNION ALL
                                    SELECT A1.CUST_NO
                                         , A1.BS_CUST_NO    
                                    FROM (SELECT CUST_NO
                                               , BS_CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A1
                                       , CRS.TB_GD_M_CUST A2
                                    WHERE A1.CUST_NO = A2.CUST_NO
                                      AND A2.CUST_KND IN ('2', '4')
                                   ) B1
                                 , CRS.TB_GD_D_ACT B2
                                 , CRS.TB_GD_MAT_PRD B3
                              WHERE B2.RPT_YM = in_rpt_ym
                                AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                AND B1.CUST_NO = B2.CUST_NO
                                AND B2.RPT_YM = B3.RPT_YM
                                AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                AND B2.LGRTP_CD = B3.LGRTP_CD
                                AND B2.MIDTP_CD = B3.MIDTP_CD
                                AND B2.SMTP_CD = B3.SMTP_CD
                                AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                AND B2.PRD_DSCD = B3.PRD_DSCD
                                AND B3.RPT_YN = 'Y'                                                                      
                                GROUP BY B1.BS_CUST_NO
                             ) E2
                           , CRS.TB_GD_D_DDLG_BS E4
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym 
                             ) E6
                           , TB_MAT_REPRS_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                          , (SELECT A1.CUST_NO
                                   , DECODE(COUNT(0), 0, 'N', 'Y')                        AS FOR_DUE_EXISTS
                              FROM TB_MAT_CNTRY_DUE A1
                              WHERE TAX_CNTRY_CD != 'KR'
                              GROUP BY A1.CUST_NO
                             ) E10
                        WHERE E4.RPT_YM = in_rpt_ym
                          AND E4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND E1.CUST_NO = E2.BS_CUST_NO                          
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND E1.CUST_NO = E10.CUST_NO(+)
                          AND E4.RPT_TRTY_DSCD = NVL(E5.RPT_TRTY_DSCD, '01')
                          AND E1.CUST_KND IN ('2', '4')
                          AND E1.NW_PRX_YN = 'N'
                          AND E4.BS_AMT_LCLCD = '01'
                          AND E4.BS_AMT_SCLCD = '03'
                          AND E2.ACT_EVL_FRCR_RMND > E4.TRTY_BS_AMT
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                  FROM CRS.TB_GD_M_DDLG A1
                                                  WHERE RPT_YM = v_before_rpt_ym
                                                  AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                                )                                                          /**전년도 비협조 또는 보고대상자는 이전에 저장을 해서 제외 */
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                 FROM CRS.TB_GD_M_XCP_CRP A1
                                                 WHERE A1.RPT_YM = in_rpt_ym
                                                   AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                   AND A1.RPT_YN = 'Y'
                                                   AND A1.DFN_YN  = 'Y'
                                                 )                                                     /*예외법인 제외*/   
                       ) F1
                  ) G1
            WHERE G1.CBC_CNFM_DSCD = 'Y'
            ; 

        /**법인 신규 고객*/
        CURSOR cur_new_corp IS
            SELECT G1.RPT_YM
                 , G1.CUST_NO
                 , G1.RPT_TRTY_DSCD
                 , G1.CNTRY_CD
                 , G1.LST_ACC_NO		 
                 , G1.DDLG_BRCH_CD
                 , G1.PRV_DDLG_BRCH_CD
                 , G1.DDLG_MG_EMP
                 , G1.PRV_DDLG_MG_EMP
                 , G1.DDLG_BRCH_CHG_YN
                 , G1.CUST_KIND
                 , G1.NW_PRX_YN
                 , G1.RMND_BS_DT
                 , G1.ACT_EVL_RMND
                 , G1.INT_ERN_AMT
                 , G1.DVD_ERN_AMT
                 , G1.ETC_ERN_AMT
                 , G1.ASST_SLN_RDP_AMT
                 , G1.CRCD
                 , G1.ACT_EVL_FRCR_RMND
                 , G1.INT_ERN_FRCR_AMT
                 , G1.DVD_ERN_FRCR_AMT
                 , G1.ETC_ERN_FRCR_AMT
                 , G1.ASST_SLN_RDP_FRCR_AMT
                 , G1.CLSN_DT
                 , G1.CLSN_PRCS_EMPNO
                 , G1.CLSN_YN
                 , G1.DDLG_OBJ_YN
                 , G1.CNWR_PSN_DSCD
                 , G1.DDLG_CPLT_DSCD
                 , G1.DDLG_RSL_DSCD
                 , G1.DDLG_CPLT_DT
                 , G1.DDLG_CPLT_YN
                 , G1.DCM_CNFM_XST_YN
                 , G1.CUST_RLT_OPNN_XST_YN
                 , G1.RPT_OBJ_YN
                 , G1.RPT_OBJ_DSCD
                 , G1.ACT_AMT_DSCD
                 , G1.DCM_CNFM_DSCD
                 , G1.CUST_RTL_OPNN_DSCD
                 , G1.DDLG_XCN_RQS_STCD
                 , G1.DDLG_XCN_RQS_DT
                 , G1.DDLG_XCN_PRCS_DT
                 , G1.CBC_CNFM_DSCD
                 , G1.CUST_DUE_EXISTS
                 , G1.FOR_DUE_EXISTS
                 , G1.CUST_KND_EXISTS		 
                 , G1.CNTRY_CD_EXISTS
                 , G1.CNTRY_KND_EXISTS
                 , G1.NM_ENG_EXISTS
                 , G1.NM_LENGTH_EXISTS
                 , G1.ENG_ADDR_EXISTS
                 , G1.HOME_ADDR_EXISTS
                 , G1.OFFICE_ADDR_EXISTS
                 , G1.LST_FLG_EXISTS
                 , G1.FNDA_EXISTS
                 , G1.CDD_NAT_CD_EXISTS
                 , G1.CDD_FRGN_ENG_NM_EXISTS
                 , G1.CDD_FRGN_ATL_ADR_EXISTS
                 , G1.CDD_REAL_POSN_NATN_EXISTS
                 , G1.CDD_REAL_POSN_ENG_EXISTS
                 , G1.CDD_REAL_POSN_LENGTH_EXISTS
                 , G1.CDD_REP_FRGNER_NATN_EXISTS
                 , G1.CDD_OFCE_NAT_CD_EXISTS
                 , G1.CDD_MAIN_NAT_CD_EXISTS
                 , G1.CDD_ABRD_RES_YN_EXISTS
                 , G1.CDD_ABRD_RES_NAT_CD_EXISTS
                 , G1.CNTC_RGS_DT
            FROM (SELECT F1.RPT_YM
                       , F1.CUST_NO
                       , F1.RPT_TRTY_DSCD
                       , F1.CNTRY_CD
                       , F1.LST_ACC_NO                       
		       , F1.DDLG_BRCH_CD
                       , F1.PRV_DDLG_BRCH_CD
                       , F1.DDLG_MG_EMP
                       , F1.PRV_DDLG_MG_EMP
                       , F1.DDLG_BRCH_CHG_YN
                       , F1.CUST_KIND
                       , F1.NW_PRX_YN
                       , F1.RMND_BS_DT
                       , F1.ACT_EVL_RMND
                       , F1.INT_ERN_AMT
                       , F1.DVD_ERN_AMT
                       , F1.ETC_ERN_AMT
                       , F1.ASST_SLN_RDP_AMT
                       , F1.CRCD
                       , F1.ACT_EVL_FRCR_RMND
                       , F1.INT_ERN_FRCR_AMT
                       , F1.DVD_ERN_FRCR_AMT
                       , F1.ETC_ERN_FRCR_AMT
                       , F1.ASST_SLN_RDP_FRCR_AMT
                       , F1.CLSN_DT
                       , F1.CLSN_PRCS_EMPNO
                       , F1.CLSN_YN
                       , F1.DDLG_OBJ_YN
                       , F1.CNWR_PSN_DSCD
                       , F1.DDLG_CPLT_DSCD
                       , F1.DDLG_RSL_DSCD
                       , F1.DDLG_CPLT_DT
                       , F1.DDLG_CPLT_YN
                       , F1.DCM_CNFM_XST_YN
                       , F1.CUST_RLT_OPNN_XST_YN
                       , F1.RPT_OBJ_YN
                       , F1.RPT_OBJ_DSCD            
                       , F1.ACT_AMT_DSCD
                       , F1.DCM_CNFM_DSCD
                       , F1.CUST_RTL_OPNN_DSCD
                       , F1.DDLG_XCN_RQS_STCD
                       , F1.DDLG_XCN_RQS_DT
                       , F1.DDLG_XCN_PRCS_DT
                       , CASE WHEN    F1.CNTRY_CD_EXISTS = 'Y'
                                   OR F1.CUST_KND_EXISTS = 'Y'		       
                                   OR F1.NM_ENG_EXISTS = 'Y' 
                                   OR F1.NM_LENGTH_EXISTS = 'Y' 
                                   OR F1.ENG_ADDR_EXISTS = 'Y' 
                                   OR F1.HOME_ADDR_EXISTS = 'Y' 
                                   OR F1.OFFICE_ADDR_EXISTS = 'Y' 
                                   OR F1.FOR_DUE_EXISTS = 'Y' 
                                   OR F1.LST_FLG_EXISTS = 'Y'
                                   OR F1.FNDA_EXISTS = 'Y'
                                   OR F1.CNTRY_KND_EXISTS = 'Y'
                                   OR F1.CDD_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ENG_NM_EXISTS = 'Y'
                                   OR F1.CDD_FRGN_ATL_ADR_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_NATN_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_ENG_EXISTS = 'Y'
                                   OR F1.CDD_REAL_POSN_LENGTH_EXISTS = 'Y'
                                   OR F1.CDD_REP_FRGNER_NATN_EXISTS = 'Y'
                                   OR F1.CDD_OFCE_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_MAIN_NAT_CD_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_YN_EXISTS = 'Y'
                                   OR F1.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y'
                              THEN 'Y'
                              ELSE 'N'
                         END                                                                                   AS CBC_CNFM_DSCD
                       , F1.CUST_DUE_EXISTS
                       , F1.FOR_DUE_EXISTS
                       , F1.CUST_KND_EXISTS		       
                       , F1.CNTRY_CD_EXISTS
                       , F1.CNTRY_KND_EXISTS
                       , F1.NM_ENG_EXISTS
                       , F1.NM_LENGTH_EXISTS
                       , F1.ENG_ADDR_EXISTS
                       , F1.HOME_ADDR_EXISTS
                       , F1.OFFICE_ADDR_EXISTS
                       , F1.LST_FLG_EXISTS
                       , F1.FNDA_EXISTS
                       , F1.CDD_NAT_CD_EXISTS
                       , F1.CDD_FRGN_ENG_NM_EXISTS
                       , F1.CDD_FRGN_ATL_ADR_EXISTS
                       , F1.CDD_REAL_POSN_NATN_EXISTS
                       , F1.CDD_REAL_POSN_ENG_EXISTS
                       , F1.CDD_REAL_POSN_LENGTH_EXISTS
                       , F1.CDD_REP_FRGNER_NATN_EXISTS
                       , F1.CDD_OFCE_NAT_CD_EXISTS
                       , F1.CDD_MAIN_NAT_CD_EXISTS
                       , F1.CDD_ABRD_RES_YN_EXISTS
                       , F1.CDD_ABRD_RES_NAT_CD_EXISTS
                       , F1.CNTC_RGS_DT
                  FROM (SELECT in_rpt_ym                                                                       AS RPT_YM
                             , E1.CUST_NO
                             , NVL(E5.RPT_TRTY_DSCD, '01')                                                     AS RPT_TRTY_DSCD
                             , E1.CNTRY_CD
                             , E1.LST_ACC_NO                             
			     , NVL(E6.DDLG_BRCH_CD, E1.MG_BRCH_CD)                                             AS DDLG_BRCH_CD
                             , E6.PRV_DDLG_BRCH_CD
                             , NVL(E6.DDLG_MG_EMP, E1.CUST_MG_EMP)                                             AS DDLG_MG_EMP
                             , E6.PRV_DDLG_MG_EMP
                             , NVL(E6.DDLG_BRCH_CHG_YN, 'N')                                                   AS DDLG_BRCH_CHG_YN
                             , E1.CUST_KND                                                                     AS CUST_KIND
                             , E1.NW_PRX_YN
                             , v_rmnd_bs_dt                                                                    AS RMND_BS_DT
                             , E2.ACT_EVL_RMND
                             , E2.INT_ERN_AMT
                             , E2.DVD_ERN_AMT
                             , E2.ETC_ERN_AMT
                             , E2.ASST_SLN_RDP_AMT
                             , v_crcd                                                                          AS CRCD
                             , E2.ACT_EVL_FRCR_RMND
                             , E2.INT_ERN_FRCR_AMT
                             , E2.DVD_ERN_FRCR_AMT
                             , E2.ETC_ERN_FRCR_AMT
                             , E2.ASST_SLN_RDP_FRCR_AMT  
                             , E6.CLSN_DT
                             , E6.CLSN_PRCS_EMPNO
                             , NVL(E6.CLSN_YN, 'N')                                                            AS CLSN_YN
                             , NVL(E6.DDLG_OBJ_YN, 'Y')                                                        AS DDLG_OBJ_YN
                             , NVL(E6.CNWR_PSN_DSCD, '0')                                                      AS CNWR_PSN_DSCD
                             , NVL(E6.DDLG_CPLT_DSCD, '0')                                                     AS DDLG_CPLT_DSCD
                             , NVL(E6.DDLG_RSL_DSCD, '0')                                                      AS DDLG_RSL_DSCD
                             , E6.DDLG_CPLT_DT
                             , NVL(E6.DDLG_CPLT_YN, 'N')                                                       AS DDLG_CPLT_YN
                             , NVL(E6.DCM_CNFM_XST_YN, 'N')                                                    AS DCM_CNFM_XST_YN
                             , NVL(E6.CUST_RLT_OPNN_XST_YN, 'N')                                               AS CUST_RLT_OPNN_XST_YN
                             , NVL(E6.RPT_OBJ_YN, 'N')                                                         AS RPT_OBJ_YN
                             , NVL(E6.RPT_OBJ_DSCD, '00')                                                      AS RPT_OBJ_DSCD
                             , '0'                                                                             AS ACT_AMT_DSCD
                             , '0'                                                                             AS DCM_CNFM_DSCD
                             , '0'                                                                             AS CUST_RTL_OPNN_DSCD
                             , E6.DDLG_XCN_RQS_STCD
                             , E6.DDLG_XCN_RQS_DT
                             , E6.DDLG_XCN_PRCS_DT
                             , CASE WHEN NVL(E1.CUST_KND, '1') IN ('3', '4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CUST_KND_EXISTS
                             , DECODE(E1.CNTRY_CD, 'KR', 'N', 'Y')                                             AS CNTRY_CD_EXISTS   
                             , CASE WHEN NVL(E1.CNTRY_KND, '1') IN ('4') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CNTRY_KND_EXISTS
                             , CASE WHEN REGEXP_LIKE(E1.CUST_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS NM_ENG_EXISTS
                             , CASE WHEN TRUNC(LENGTHB(E1.CUST_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS NM_LENGTH_EXISTS
                             , 'N'                                                                             AS ENG_ADDR_EXISTS              /**주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS HOME_ADDR_EXISTS             /**집주소 영문으로 되어 있는지*/
                             , 'N'                                                                             AS OFFICE_ADDR_EXISTS           /**사무실 영문으로 되어 있는지*/
                             , CASE WHEN E7.CUST_NO IS NOT NULL THEN 'Y'                                           
                                    ELSE 'N'                                                           
                               END                                                                             AS CUST_DUE_EXISTS              /**본인확인서제출여부*/
                             , E10.FOR_DUE_EXISTS                                                              AS FOR_DUE_EXISTS               /**외국인 본인확인서제출여부*/
                             , CASE WHEN E1.LST_FLG IS NULL THEN 'M'                                               
                                    WHEN E1.LST_FLG = 'N'   THEN 'Y'                                               
                                    ELSE 'N'                                                           
                               END                                                                             AS LST_FLG_EXISTS               /**상장여부*/
                             , CASE WHEN E1.BIRTH_DT IS NULL THEN 'M'
                                    WHEN E1.BIRTH_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_rmnd_bs_dt, 'YYYYMMDD'), -24), 'YYYYMMDD') THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS FNDA_EXISTS                  /**설립일자 체크*/
                             , CASE WHEN E1.CDD_NAT_CD IS NOT NULL AND E1.CDD_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_NAT_CD_EXISTS            /**CDD 국적*/
                             , CASE WHEN E1.CDD_FRGN_ENG_NM IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ENG_NM_EXISTS       /**CDD 외국인영문이름 존재 여부*/
                             , CASE WHEN E1.CDD_FRGN_ATL_ADR IS NOT NULL THEN 'Y'                       
                                    ELSE 'N'                                       
                               END                                                                             AS CDD_FRGN_ATL_ADR_EXISTS      /**CDD 외국인실제거주주소 여부*/
                             , CASE WHEN E1.CDD_REAL_POSN_NATN IS NOT NULL AND E1.CDD_REAL_POSN_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_NATN_EXISTS    /**CDD 실소유자국적 외국국적 여부 */
                             , CASE WHEN REGEXP_LIKE(E1.CDD_REAL_POSN_KR_NM, '[a-zA-Z]') THEN 'Y'
                                    ELSE 'N' 
                               END                                                                             AS CDD_REAL_POSN_ENG_EXISTS     /**CDD 실소자확인생략성명 영문 여부*/
                             , CASE WHEN TRUNC(LENGTHB(E1.CDD_REAL_POSN_KR_NM) / 2) >= 4 THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REAL_POSN_LENGTH_EXISTS  /**CDD 실소자확인생략성명 4자 이상 여부*/
                             , CASE WHEN E1.CDD_REP_FRGNER_NATN IS NOT NULL AND E1.CDD_REP_FRGNER_NATN != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_REP_FRGNER_NATN_EXISTS   /**CDD 대표자.국적 외국국적 여부*/
                             , CASE WHEN E1.CDD_OFCE_NAT_CD IS NOT NULL AND E1.CDD_OFCE_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_OFCE_NAT_CD_EXISTS       /**CDD 사업장국적코드 외국국적 여부*/
                             , CASE WHEN E1.CDD_MAIN_NAT_CD IS NOT NULL AND E1.CDD_MAIN_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_MAIN_NAT_CD_EXISTS       /**CDD 본점국적코드 외국국적 여부*/
                             , NVL(E1.CDD_ABRD_RES_YN, 'N')                                                    AS CDD_ABRD_RES_YN_EXISTS       /**CDD 해외거주여부 존재 여부*/
                             , CASE WHEN E1.CDD_ABRD_RES_NAT_CD IS NOT NULL AND E1.CDD_ABRD_RES_NAT_CD != '410' THEN 'Y'
                                    ELSE 'N'
                               END                                                                             AS CDD_ABRD_RES_NAT_CD_EXISTS   /**CDD 해외거주국가코드*/                             
                             , E9.CNTC_RGS_DT
                        FROM CRS.TB_GD_M_CUST E1
                           , (SELECT B1.BS_CUST_NO
                                   , SUM(NVL(ACT_EVL_RMND, 0))                          AS ACT_EVL_RMND
                                   , SUM(NVL(INT_ERN_AMT, 0))                           AS INT_ERN_AMT
                                   , SUM(NVL(DVD_ERN_AMT, 0))                           AS DVD_ERN_AMT
                                   , SUM(NVL(ETC_ERN_AMT, 0))                           AS ETC_ERN_AMT
                                   , SUM(NVL(ASST_SLN_RDP_AMT, 0))                      AS ASST_SLN_RDP_AMT
                                   , SUM(NVL(ACT_EVL_FRCR_RMND, 0))                     AS ACT_EVL_FRCR_RMND
                                   , SUM(NVL(INT_ERN_FRCR_AMT, 0))                      AS INT_ERN_FRCR_AMT
                                   , SUM(NVL(DVD_ERN_FRCR_AMT, 0))                      AS DVD_ERN_FRCR_AMT
                                   , SUM(NVL(ETC_ERN_FRCR_AMT, 0))                      AS ETC_ERN_FRCR_AMT
                                   , SUM(NVL(ASST_SLN_RDP_FRCR_AMT, 0))                 AS ASST_SLN_RDP_FRCR_AMT
                              FROM (SELECT /*+ full(A1) */ A1.CUST_NO
                                         , A1.CUST_NO                                   AS BS_CUST_NO        
                                    FROM CRS.TB_GD_M_CUST A1
                                       , (SELECT CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A2
                                    WHERE A1.CUST_NO = A2.CUST_NO(+)
                                      AND A1.CUST_KND IN ('2', '4')
                                      AND A2.CUST_NO IS NULL          
                                    UNION ALL
                                    SELECT A1.CUST_NO
                                         , A1.BS_CUST_NO    
                                    FROM (SELECT CUST_NO
                                               , BS_CUST_NO
                                          FROM CRS.TB_GD_M_SMPR_CUST
                                          WHERE RPT_YM = in_rpt_ym
                                            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                         ) A1
                                       , CRS.TB_GD_M_CUST A2
                                    WHERE A1.CUST_NO = A2.CUST_NO
                                      AND A2.CUST_KND IN ('2', '4')
                                   ) B1
                                 , CRS.TB_GD_D_ACT B2
                                 , CRS.TB_GD_MAT_PRD B3
                              WHERE B2.RPT_YM = in_rpt_ym
                                AND B2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd)                     /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                                AND B1.CUST_NO = B2.CUST_NO
                                AND B2.RPT_YM = B3.RPT_YM
                                AND B3.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                AND B2.LGRTP_CD = B3.LGRTP_CD
                                AND B2.MIDTP_CD = B3.MIDTP_CD
                                AND B2.SMTP_CD = B3.SMTP_CD
                                AND B2.DETL_TP_CD = B3.DETL_TP_CD
                                AND B2.PRD_DSCD = B3.PRD_DSCD
                                AND B3.RPT_YN = 'Y'                                                                      
                                GROUP BY B1.BS_CUST_NO
                             ) E2
                           , (SELECT A1.RPT_TRTY_DSCD
                                   , A1.CNTRY_CD
                              FROM CRS.TB_GD_M_TRTY A1
                              WHERE A1.USE_YN = 'Y' 
                             ) E5
                           , (SELECT A1.CUST_NO
                                   , A1.DDLG_BRCH_CD
                                   , A1.PRV_DDLG_BRCH_CD
                                   , A1.DDLG_MG_EMP
                                   , A1.PRV_DDLG_MG_EMP 
                                   , A1.DDLG_BRCH_CHG_YN
                                   , A1.CLSN_DT
                                   , A1.CLSN_PRCS_EMPNO
                                   , A1.CLSN_YN
                                   , A1.DDLG_OBJ_YN
                                   , A1.CNWR_PSN_DSCD
                                   , A1.DDLG_CPLT_DSCD
                                   , A1.DDLG_RSL_DSCD
                                   , A1.DDLG_CPLT_DT
                                   , A1.DDLG_CPLT_YN
                                   , A1.DCM_CNFM_XST_YN
                                   , A1.CUST_RLT_OPNN_XST_YN
                                   , A1.RPT_OBJ_YN
                                   , A1.RPT_OBJ_DSCD
                                   , A1.DDLG_XCN_RQS_STCD
                                   , A1.DDLG_XCN_RQS_DT
                                   , A1.DDLG_XCN_PRCS_DT
                              FROM CRS.TB_GD_M_DDLG A1
                              WHERE A1.RPT_YM = v_backup_ym 
                             ) E6
                           , TB_MAT_REPRS_DUE E7
                           , (SELECT A1.CUST_NO
                                   , MIN(A1.CNTC_RGS_DT) AS CNTC_RGS_DT
                              FROM TB_GD_L_DDLG_CUST_CNCT A1
                              WHERE RPT_YM = in_rpt_ym
                              GROUP BY A1.CUST_NO
                             ) E9
                           , (SELECT A1.CUST_NO
                                   , DECODE(COUNT(0), 0, 'N', 'Y')                        AS FOR_DUE_EXISTS
                              FROM TB_MAT_CNTRY_DUE A1
                              WHERE TAX_CNTRY_CD != 'KR'
                              GROUP BY A1.CUST_NO
                             ) E10
                        WHERE E1.CUST_NO = E2.BS_CUST_NO                          
                          AND E1.CNTRY_CD = E5.CNTRY_CD(+)
                          AND E1.CUST_NO = E6.CUST_NO(+)
                          AND E1.CUST_NO = E7.CUST_NO(+)
                          AND E1.CUST_NO = E9.CUST_NO(+)
                          AND E1.CUST_NO = E10.CUST_NO(+)
                          AND NVL(E5.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                          AND E1.CUST_KND IN ('2', '4')
                          AND E1.NW_PRX_YN = 'Y'
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                  FROM CRS.TB_GD_M_DDLG A1
                                                  WHERE RPT_YM = v_before_rpt_ym
                                                  AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                                )                                                          /**전년도 비협조 또는 보고대상자는 이전에 저장을 해서 제외 */
                          AND E1.CUST_NO NOT IN (SELECT A1.CUST_NO
                                                 FROM CRS.TB_GD_M_XCP_CRP A1
                                                 WHERE A1.RPT_YM = in_rpt_ym
                                                   AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                   AND A1.RPT_YN = 'Y'
                                                   AND A1.DFN_YN  = 'Y'
                                                )                                                           /*예외법인 제외*/                             
                       ) F1
                  ) G1
            WHERE G1.CBC_CNFM_DSCD = 'Y'
            ; 
        
        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_M_DDLG';
            v_btch_prgm_nm:= '실사대상기본 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';
            v_backup_ym := '999906';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

           /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';
            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                out_msg    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            BEGIN
              SELECT A.RMND_BS_DT
                   , A.DDLG_ST_DT
                   , A.RPRT_CLSN_YN
               INTO
                     v_rmnd_bs_dt
                   , v_ddlg_st_dt
                   , v_rprt_clsn_yn
              FROM TB_GD_M_DDLG_BS A
              WHERE A.RPT_YM = in_rpt_ym
                AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
            
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  v_stts_cod := '20';
                  v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
              RAISE define_user_error;
            END;
            
            /**실사시작일자 전에 실행*/
            IF v_ddlg_st_dt <= TO_CHAR(SYSDATE, 'YYYYMMDD') THEN
                v_stts_cod := '21';
                v_rmks    := '실사시작일자 전에 실행 되어야 합니다.';
                RAISE define_user_error;
            END IF;

            BEGIN
                SELECT A.RMND_BS_DT
                     , A.DDLG_ST_DT
                     , A.RPRT_CLSN_YN
                 INTO
                       v_rmnd_bs_dt
                     , v_ddlg_st_dt
                     , v_rprt_clsn_yn
                FROM TB_GD_M_DDLG_BS A
                WHERE A.RPT_YM = in_rpt_ym
                  AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        v_stts_cod := '20';
                        v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
                        RAISE define_user_error;
            END;
            
            IF v_rprt_clsn_yn = 'Y' THEN
                v_stts_cod := '22';
                v_rmks    := '보고서마감를 하였습니다. 마감해지 후 배치를 실행하세요.';
                RAISE define_user_error;
            END IF;
            
	    SELECT COUNT(0)
                 INTO 
                   v_temp_cnt1
            FROM TB_GD_M_XCP_CRP A1
            WHERE A1.RPT_YM = in_rpt_ym
              AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
              AND A1.DFN_YN = 'N'
            ;
            
            IF v_temp_cnt1 > 0 THEN
                v_stts_cod := '23';
                v_rmks    := '예외법인데이타 중에 확정하지 않은 데이타가 존재합니다.';
                RAISE define_user_error;
            END IF;

            /**환율과 잔액기준일자 다른 경우 계좌정보*/
            SELECT COUNT(0)
                 INTO
                   v_trty_cnt
            FROM (SELECT DISTINCT RMND_BS_DT
                       , BS_EXRT
                  FROM TB_GD_M_DDLG_BS A
                  WHERE A.RPT_YM = in_rpt_ym
                 ) B;

            /**환율과 잔액기준일자 세팅*/
            SELECT RMND_BS_DT
                 , CRCD
                 INTO 
                   v_rmnd_bs_dt
                 , v_crcd
            FROM TB_GD_M_DDLG_BS A
            WHERE A.RPT_YM = in_rpt_ym
            AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;

            /**이전 년도 보고 또는 비보고대상자 찾기위해서*/ 
            IF in_rpt_trty_dscd = '01' THEN
                IF in_rpt_ym >= '201507' THEN
                    SELECT MAX(RPT_YM)
                         INTO 
                           v_before_rpt_ym  
                    FROM TB_GD_M_DDLG A1
                    WHERE A1.RPT_YM < in_rpt_ym
                    AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                    ;
                END IF;
            ELSE
                IF in_rpt_ym >= '201607' THEN
                    SELECT MAX(RPT_YM)
                         INTO 
                           v_before_rpt_ym  
                    FROM TB_GD_M_DDLG A1
                    WHERE A1.RPT_YM < in_rpt_ym
                      AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                    ;
                END IF;
            END IF;
	    v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            

	    /*-------------------------------------------------------------------------------------------------------------
            *[실사전산내역 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.02';
            v_btch_step_nm := '[실사전산내역 시작]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM TB_GD_L_DDLG_CBC B1
            WHERE B1.RPT_YM = in_rpt_ym
              AND B1.CUST_NO IN (SELECT A1.CUST_NO
                                 FROM TB_GD_M_DDLG A1
                                 WHERE A1.RPT_YM = in_rpt_ym
                                   AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                );
            
	    v_btch_cnt := NVL(SQL%ROWCOUNT,0);

	    COMMIT;

	    
	    /*-------------------------------------------------------------------------------------------------------------
            *[실사전산내역 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.03';
            v_btch_step_nm := '[실사전산내역 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            IF in_input_dscd = 'I' THEN

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 백업 삭제 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
                v_btch_step_nm := '[실사대상기본 백업 삭제 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                DELETE FROM TB_GD_M_DDLG
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;
                

	        v_btch_cnt := NVL(SQL%ROWCOUNT,0);
	        
	        COMMIT;

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 백업 삭제 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.05';
                v_btch_step_nm := '[실사대상기본 백업 삭제 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 백업 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.06';
                v_btch_step_nm := '[실사대상기본 백업 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


                INSERT INTO TB_GD_M_DDLG NOLOGGING ( RPT_YM
                                                   , RPT_TRTY_DSCD
                                                   , CUST_NO
                                                   , CNTRY_CD
                                                   , LST_ACC_NO
                                                   , DDLG_BRCH_CD
                                                   , PRV_DDLG_BRCH_CD
                                                   , DDLG_BRCH_CHG_YN
                                                   , DDLG_MG_EMP
                                                   , PRV_DDLG_MG_EMP
                                                   , CUST_KIND
                                                   , NW_PRX_YN
                                                   , RMND_BS_DT
                                                   , ACT_EVL_RMND
                                                   , INT_ERN_AMT
                                                   , DVD_ERN_AMT
                                                   , ETC_ERN_AMT
                                                   , ASST_SLN_RDP_AMT
                                                   , CRCD
                                                   , ACT_EVL_FRCR_RMND
                                                   , INT_ERN_FRCR_AMT
                                                   , DVD_ERN_FRCR_AMT
                                                   , ETC_ERN_FRCR_AMT
                                                   , ASST_SLN_RDP_FRCR_AMT
                                                   , CLSN_DT
                                                   , CLSN_PRCS_EMPNO
                                                   , CLSN_YN
                                                   , DDLG_OBJ_YN
                                                   , ACT_AMT_DSCD
                                                   , CBC_CNFM_DSCD
                                                   , DCM_CNFM_DSCD
                                                   , CUST_RTL_OPNN_DSCD
                                                   , CNWR_PSN_DSCD
                                                   , DDLG_CPLT_DSCD
                                                   , DDLG_RSL_DSCD
                                                   , DDLG_CPLT_DT
                                                   , DDLG_CPLT_YN
                                                   , DCM_CNFM_XST_YN
                                                   , CUST_RLT_OPNN_XST_YN
                                                   , RPT_OBJ_YN
                                                   , RPT_OBJ_DSCD
                                                   , DDLG_XCN_RQS_STCD
                                                   , DDLG_XCN_RQS_DT
                                                   , DDLG_XCN_PRCS_DT
                                                   , FST_ID
                                                   , FST_DT
                                                   , LT_ID
                                                   , LT_DT
                                                   )
                                                   SELECT v_backup_ym AS RPT_YM
                                                        , RPT_TRTY_DSCD
                                                        , CUST_NO
                                                        , CNTRY_CD
                                                        , LST_ACC_NO
                                                        , DDLG_BRCH_CD
                                                        , PRV_DDLG_BRCH_CD
                                                        , DDLG_BRCH_CHG_YN
                                                        , DDLG_MG_EMP
                                                        , PRV_DDLG_MG_EMP
                                                        , CUST_KIND
                                                        , NW_PRX_YN
                                                        , RMND_BS_DT
                                                        , ACT_EVL_RMND
                                                        , INT_ERN_AMT
                                                        , DVD_ERN_AMT
                                                        , ETC_ERN_AMT
                                                        , ASST_SLN_RDP_AMT
                                                        , CRCD
                                                        , ACT_EVL_FRCR_RMND
                                                        , INT_ERN_FRCR_AMT
                                                        , DVD_ERN_FRCR_AMT
                                                        , ETC_ERN_FRCR_AMT
                                                        , ASST_SLN_RDP_FRCR_AMT
                                                        , CLSN_DT
                                                        , CLSN_PRCS_EMPNO
                                                        , CLSN_YN
                                                        , DDLG_OBJ_YN
                                                        , ACT_AMT_DSCD
                                                        , CBC_CNFM_DSCD
                                                        , DCM_CNFM_DSCD
                                                        , CUST_RTL_OPNN_DSCD
                                                        , CNWR_PSN_DSCD
                                                        , DDLG_CPLT_DSCD
                                                        , DDLG_RSL_DSCD
                                                        , DDLG_CPLT_DT
                                                        , DDLG_CPLT_YN
                                                        , DCM_CNFM_XST_YN
                                                        , CUST_RLT_OPNN_XST_YN
                                                        , RPT_OBJ_YN
                                                        , RPT_OBJ_DSCD
                                                        , DDLG_XCN_RQS_STCD
                                                        , DDLG_XCN_RQS_DT
                                                        , DDLG_XCN_PRCS_DT
                                                        , FST_ID
                                                        , FST_DT
                                                        , LT_ID
                                                        , LT_DT
                                                   FROM TB_GD_M_DDLG A1
                                                   WHERE A1.RPT_YM = in_rpt_ym
                                                     AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                ;
                
	        v_btch_cnt := NVL(SQL%ROWCOUNT,0);
	        
	        COMMIT;

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 백업 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.07';
                v_btch_step_nm := '[실사대상기본 백업 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	   
	    END IF;

	    /*-------------------------------------------------------------------------------------------------------------
            *[실사대상기본 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.08';
            v_btch_step_nm := '[실사대상기본 삭제 시작]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM TB_GD_M_DDLG
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd;

	    v_btch_cnt := NVL(SQL%ROWCOUNT,0);
	    
	    COMMIT;

	    /*-------------------------------------------------------------------------------------------------------------
            *[실사대상기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.09';
            v_btch_step_nm := '[실사대상기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            IF in_input_dscd = 'I' THEN

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 이전 보고대상 고객 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.10';
                v_btch_step_nm := '[실사대상기본 개인 이전 보고대상 고객 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

		FOR v_rpt_cust IN cur_rpt_cust LOOP

                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_rpt_cust.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_rpt_cust.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_rpt_cust.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_rpt_cust.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_rpt_cust.PRV_DDLG_BRCH_CD           ;                
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_rpt_cust.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_rpt_cust.PRV_DDLG_MG_EMP             ;
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_rpt_cust.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_rpt_cust.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_rpt_cust.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_rpt_cust.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_rpt_cust.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_rpt_cust.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_rpt_cust.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_rpt_cust.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_rpt_cust.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_rpt_cust.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_rpt_cust.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_rpt_cust.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_rpt_cust.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_rpt_cust.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_rpt_cust.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_rpt_cust.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_rpt_cust.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_rpt_cust.CLSN_YN                    ;
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_rpt_cust.CUST_NO, v_rpt_cust.CUST_KIND);
                        
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
                    IF v_rpt_cust.ACT_AMT_DSCD = '2' THEN
                        /**고액 대상자는 문서확인과 의견 실사가 같이 등록 되어야 함.*/
	        
                        IF v_rpt_cust.CUST_DUE_EXISTS = 'Y' THEN
                            /**
                            * 확인서제출구분코드
                            * 0:확인서제출필요
                            * 1:확인서제출
                            */
                            v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        ELSE
                            /**
                            * 확인서제출구분코드
                            * 0:확인서제출필요
                            * 1:확인서제출
                            */
                            v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        END IF;
	        
                        IF v_rpt_cust.CUST_DUE_EXISTS = 'Y' AND v_rpt_cust.DCM_CNFM_XST_YN = 'Y' AND v_rpt_cust.CUST_RLT_OPNN_XST_YN = 'Y' THEN
	        
                            /**실사대상여부*/
                            v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                            
                            
                            /**실사완료일자*/
                            IF TRIM(v_rpt_cust.DDLG_CPLT_DT) IS NULL THEN
                                v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')       ;
                            ELSE
                                v_ddlg_view.DDLG_CPLT_DT     := v_rpt_cust.DDLG_CPLT_DT            ;
                            END IF;
                            /**실사완료여부 */
                            v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                   ;
                        ELSE
                            /**실사대상여부*/
                            v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                            /**실사완료일자*/
                            v_ddlg_view.DDLG_CPLT_DT      := NULL                                  ;
                            /**실사완료여부 */
                            v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                        END IF;
	        
	        
                        IF v_rpt_cust.CUST_DUE_EXISTS = 'Y' AND v_rpt_cust.DCM_CNFM_XST_YN = 'Y' AND v_rpt_cust.CUST_RLT_OPNN_XST_YN = 'Y' THEN
                            /**
                            * 실사완료구분코드
                            * 0:미진행
                            * 1:진행중
                            * 2:진행완료
                            */
                            v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        ELSIF v_rpt_cust.CUST_DUE_EXISTS = 'N' AND v_rpt_cust.DCM_CNFM_XST_YN = 'N' AND v_rpt_cust.CUST_RLT_OPNN_XST_YN = 'N' THEN
                            /**
                            * 실사완료구분코드
                            * 0:미진행
                            * 1:진행중
                            * 2:진행완료
                            */
                            v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;                    
                         ELSE
                            /**
                            * 실사완료구분코드
                            * 0:미진행
                            * 1:진행중
                            * 2:진행완료
                            */
                            v_ddlg_view.DDLG_CPLT_DSCD                := '1'                                   ; 
                        END IF;
	        
                    ELSE
                        /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
	        
                        IF v_rpt_cust.CUST_DUE_EXISTS = 'Y' THEN
                            /**실사대상여부*/
                            v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                            
                            /**
                            * 확인서제출구분코드
                            * 0:확인서제출필요
                            * 1:확인서제출
                            */
                            v_ddlg_view.CNWR_PSN_DSCD     := '1';
                            
                            /**
                            * 실사완료구분코드
                            * 0:미진행
                            * 1:진행중
                            * 2:진행완료
                            */
                            v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                            /**실사완료일자*/
                            IF TRIM(v_rpt_cust.DDLG_CPLT_DT) IS NULL THEN
                                v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                            ELSE
                                v_ddlg_view.DDLG_CPLT_DT     := v_rpt_cust.DDLG_CPLT_DT          ;
                            END IF;
                            /**실사완료여부 */
                            v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                            
                        ELSE
                            /**실사대상여부*/
                            v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                            
                            /**
                            * 확인서제출구분코드
                            * 0:확인서제출필요
                            * 1:확인서제출
                            */
                            v_ddlg_view.CNWR_PSN_DSCD     := '0';
                            /**
                            * 실사완료구분코드
                            * 0:미진행
                            * 1:진행중
                            * 2:진행완료
                            */
                            v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                            /**실사완료일자*/
                            v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                            /**실사완료여부 */
                            v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                            
                        END IF;
	        
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_rpt_cust.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_rpt_cust.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_rpt_cust.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_rpt_cust.CUST_RTL_OPNN_DSCD         ;
	        
	        
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_rpt_cust.CUST_RTL_OPNN_DSCD         ;
                        
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_rpt_cust.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_rpt_cust.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_rpt_cust.RPT_OBJ_DSCD          ;
                    
                    IF v_rpt_cust.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_rpt_cust.CUST_DUE_EXISTS = 'N' AND v_rpt_cust.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_rpt_cust.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_rpt_cust.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
	        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_rpt_cust.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_rpt_cust.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_rpt_cust.DDLG_XCN_PRCS_DT           ;          
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );

                    v_btch_cnt := v_btch_cnt + NVL(SQL%ROWCOUNT,0);
	            COMMIT;

                    IF v_rpt_cust.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_cust.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_rpt_cust.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_rpt_cust.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;
	        
	            IF v_rpt_cust.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;

                    IF v_rpt_cust.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_rpt_cust.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_rpt_cust.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_cust.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_cust.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_cust.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_cust.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;

                END LOOP;
                
		/*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 이전 보고대상 고객 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.11';
                v_btch_step_nm := '[실사대상기본 개인 이전 보고대상 고객 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 기존고객 중 고액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.12';
                v_btch_step_nm := '[실사대상기본 개인 기존고객 중 고액 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                FOR v_height_cust IN cur_height_cust LOOP

                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_height_cust.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_height_cust.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_height_cust.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_height_cust.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_height_cust.PRV_DDLG_BRCH_CD           ;
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_height_cust.DDLG_MG_EMP               ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_height_cust.PRV_DDLG_MG_EMP           ;
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_height_cust.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_height_cust.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_height_cust.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_height_cust.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_height_cust.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_height_cust.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_height_cust.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_height_cust.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_height_cust.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_height_cust.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_height_cust.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_height_cust.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_height_cust.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_height_cust.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_height_cust.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_height_cust.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_height_cust.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_height_cust.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_height_cust.CUST_NO, v_height_cust.CUST_KIND);
	        
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
	        
                    /**고액 대상자는 문서확인과 의견 실사가 같이 등록 되어야 함.*/
                    IF v_height_cust.CUST_DUE_EXISTS = 'Y' THEN
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                    
                    ELSE
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                    END IF;
                    
                    IF v_height_cust.CUST_DUE_EXISTS = 'Y' AND v_height_cust.DCM_CNFM_XST_YN = 'Y' AND v_height_cust.CUST_RLT_OPNN_XST_YN = 'Y' THEN
                      
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                            
                            
                        /**실사완료일자*/
                        IF TRIM(v_height_cust.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_height_cust.DDLG_CPLT_DT          ;
                        END IF;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                   ;
                    
                    ELSE
                      
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                  ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
                    
                    IF v_height_cust.CUST_DUE_EXISTS = 'Y' AND v_height_cust.DCM_CNFM_XST_YN = 'Y' AND v_height_cust.CUST_RLT_OPNN_XST_YN = 'Y' THEN
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                    ELSIF v_height_cust.CUST_DUE_EXISTS = 'N' AND v_height_cust.DCM_CNFM_XST_YN = 'N' AND v_height_cust.CUST_RLT_OPNN_XST_YN = 'N' THEN
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                    ELSE
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '1'                                   ; 
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_height_cust.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_height_cust.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_height_cust.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_height_cust.CUST_RTL_OPNN_DSCD         ;
                    
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                    
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_height_cust.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_height_cust.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_height_cust.RPT_OBJ_DSCD          ;
                    
                    IF v_height_cust.CLSN_YN  = 'Y' THEN
                      /**
                      * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                      */
                      IF v_height_cust.CUST_DUE_EXISTS = 'N' AND v_height_cust.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                          IF v_height_cust.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_height_cust.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                              v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                          END IF;
                      END IF;
                    END IF;
                    
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_height_cust.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_height_cust.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_height_cust.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );

                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
                  
                    IF v_height_cust.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_height_cust.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_height_cust.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_height_cust.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;

	            IF v_height_cust.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
	        
                    IF v_height_cust.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_height_cust.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_height_cust.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_height_cust.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_height_cust.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_height_cust.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_height_cust.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_height_cust.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_height_cust.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_height_cust.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_height_cust.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_height_cust.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;

                END LOOP;

	        
                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 기존고객 중 고액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.13';
                v_btch_step_nm := '[실사대상기본 개인 기존고객 중 고액 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 기존고객 중 소액 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.14';
                v_btch_step_nm := '[실사대상기본 개인 기존고객 중 소액 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                FOR v_small_cust IN cur_small_cust LOOP
                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_small_cust.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_small_cust.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_small_cust.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_small_cust.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_small_cust.PRV_DDLG_BRCH_CD           ;
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_small_cust.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_small_cust.PRV_DDLG_MG_EMP             ;
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_small_cust.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_small_cust.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_small_cust.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_small_cust.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_small_cust.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_small_cust.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_small_cust.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_small_cust.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_small_cust.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_small_cust.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_small_cust.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_small_cust.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_small_cust.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_small_cust.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_small_cust.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_small_cust.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_small_cust.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_small_cust.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_small_cust.CUST_NO, v_small_cust.CUST_KIND);
                    
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
                    /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
                    
                    IF v_small_cust.CUST_DUE_EXISTS = 'Y' THEN
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                        /**실사완료일자*/
                        IF TRIM(v_small_cust.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_small_cust.DDLG_CPLT_DT          ;
                        END IF;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                        
                        ELSE
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_small_cust.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_small_cust.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_small_cust.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_small_cust.CUST_RTL_OPNN_DSCD         ;
                    
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                    
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_small_cust.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_small_cust.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_small_cust.RPT_OBJ_DSCD          ;
                    
                    IF v_small_cust.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_small_cust.CUST_DUE_EXISTS = 'N' AND v_small_cust.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_small_cust.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_small_cust.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
	        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_small_cust.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_small_cust.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_small_cust.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );

                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
                  
                   
	        
                    IF v_small_cust.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_small_cust.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_small_cust.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_small_cust.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;
	        
	            IF v_small_cust.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
		    
                    IF v_small_cust.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_small_cust.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_small_cust.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_small_cust.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_small_cust.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_small_cust.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_small_cust.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_small_cust.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_small_cust.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_small_cust.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_small_cust.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_small_cust.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;
	        
                END LOOP;

                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 기존고객 중 소액 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.15';
                v_btch_step_nm := '[실사대상기본 개인 기존고객 중 소액 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 신규 고객 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.16';
                v_btch_step_nm := '[실사대상기본 개인 신규 고객 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

               FOR v_new_cust IN cur_new_cust LOOP
	        
                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_new_cust.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_new_cust.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_new_cust.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_new_cust.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_new_cust.PRV_DDLG_BRCH_CD           ;
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_new_cust.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_new_cust.PRV_DDLG_MG_EMP             ;
                    
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_new_cust.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_new_cust.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_new_cust.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_new_cust.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_new_cust.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_new_cust.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_new_cust.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_new_cust.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_new_cust.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_new_cust.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_new_cust.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_new_cust.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_new_cust.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_new_cust.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_new_cust.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_new_cust.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_new_cust.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_new_cust.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_new_cust.CUST_NO, v_new_cust.CUST_KIND);
                
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
                    /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
                    IF v_new_cust.CUST_DUE_EXISTS = 'Y' THEN
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                        /**실사완료일자*/
                        IF TRIM(v_new_cust.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_new_cust.DDLG_CPLT_DT          ;
                        END IF;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                        
                        ELSE
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_new_cust.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_new_cust.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_new_cust.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_new_cust.CUST_RTL_OPNN_DSCD         ;
                    
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                    
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_new_cust.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_new_cust.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_new_cust.RPT_OBJ_DSCD          ;
                    
                    IF v_new_cust.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_new_cust.CUST_DUE_EXISTS = 'N' AND v_new_cust.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_new_cust.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_new_cust.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
	        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_new_cust.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_new_cust.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_new_cust.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );
                  
                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
                  
                    IF v_new_cust.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_new_cust.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_new_cust.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_new_cust.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;

	            IF v_new_cust.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
		    
                    IF v_new_cust.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_new_cust.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_new_cust.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_new_cust.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_new_cust.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_new_cust.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_new_cust.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_new_cust.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_new_cust.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_new_cust.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_cust.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_cust.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;
	        
                END LOOP;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 개인 신규 고객 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.17';
                v_btch_step_nm := '[실사대상기본 개인 신규 고객 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 이전 고객 대상 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.18';
                v_btch_step_nm := '[실사대상기본 법인 이전 고객 대상 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                FOR v_rpt_corp IN cur_rpt_corp LOOP
                
                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_rpt_corp.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_rpt_corp.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_rpt_corp.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_rpt_corp.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_rpt_corp.PRV_DDLG_BRCH_CD           ;    
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_rpt_corp.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_rpt_corp.PRV_DDLG_MG_EMP             ;    
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_rpt_corp.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_rpt_corp.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_rpt_corp.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_rpt_corp.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_rpt_corp.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_rpt_corp.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_rpt_corp.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_rpt_corp.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_rpt_corp.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_rpt_corp.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_rpt_corp.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_rpt_corp.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_rpt_corp.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_rpt_corp.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_rpt_corp.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_rpt_corp.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_rpt_corp.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_rpt_corp.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_rpt_corp.CUST_NO, v_rpt_corp.CUST_KIND);
                    
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
                
                
                    /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
                    
                    IF v_rpt_corp.CUST_DUE_EXISTS = 'Y' THEN
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                        /**실사완료일자*/
                        IF TRIM(v_rpt_corp.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_rpt_corp.DDLG_CPLT_DT          ;
                        END IF;
                
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                    
                    ELSE
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
                
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_rpt_corp.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_rpt_corp.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                        
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_rpt_corp.DCM_CNFM_DSCD              ;
                        
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_rpt_corp.CUST_RTL_OPNN_DSCD         ;
                        
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                        
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_rpt_corp.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_rpt_corp.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_rpt_corp.RPT_OBJ_DSCD          ;
                    
                    IF v_rpt_corp.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_rpt_corp.CUST_DUE_EXISTS = 'N' AND v_rpt_corp.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_rpt_corp.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_rpt_corp.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
                        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_rpt_corp.DDLG_XCN_RQS_STCD          ;
                        /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_rpt_corp.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_rpt_corp.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );

                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
                  
                    IF v_rpt_corp.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_corp.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_rpt_corp.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_rpt_corp.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;

	            IF v_rpt_corp.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_rpt_corp.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_rpt_corp.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_corp.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_rpt_corp.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_rpt_corp.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_rpt_corp.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;
                
                END LOOP;

                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 이전 고객 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.19';
                v_btch_step_nm := '[실사대상기본 법인 이전 고객 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 기존 고객 대상 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.20';
                v_btch_step_nm := '[실사대상기본 법인 기존 고객 대상 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                FOR v_pre_corp IN cur_pre_corp LOOP
	        
                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_pre_corp.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_pre_corp.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_pre_corp.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_pre_corp.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_pre_corp.PRV_DDLG_BRCH_CD           ;
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_pre_corp.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_pre_corp.PRV_DDLG_MG_EMP             ; 
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_pre_corp.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_pre_corp.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_pre_corp.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_pre_corp.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_pre_corp.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_pre_corp.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_pre_corp.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_pre_corp.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_pre_corp.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_pre_corp.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_pre_corp.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_pre_corp.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_pre_corp.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_pre_corp.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_pre_corp.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_pre_corp.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_pre_corp.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_pre_corp.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_pre_corp.CUST_NO, v_pre_corp.CUST_KIND);
                    
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
                    /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
                    IF v_pre_corp.CUST_DUE_EXISTS = 'Y' THEN
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                        /**실사완료일자*/
                        IF TRIM(v_pre_corp.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_pre_corp.DDLG_CPLT_DT          ;
                        END IF;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                        
                        ELSE
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_pre_corp.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_pre_corp.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_pre_corp.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_pre_corp.CUST_RTL_OPNN_DSCD         ;
                    
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                    
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_pre_corp.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_pre_corp.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_pre_corp.RPT_OBJ_DSCD          ;
                    
                    IF v_pre_corp.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_pre_corp.CUST_DUE_EXISTS = 'N' AND v_pre_corp.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_pre_corp.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_pre_corp.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
	        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_pre_corp.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_pre_corp.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_pre_corp.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );
	        
                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
	        
                    IF v_pre_corp.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_pre_corp.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_pre_corp.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_pre_corp.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;
	        
	            IF v_pre_corp.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
		    
                    IF v_pre_corp.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_pre_corp.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_pre_corp.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_pre_corp.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_pre_corp.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_pre_corp.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_pre_corp.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;
	        
                END LOOP;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 기존 고객 대상 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.21';
                v_btch_step_nm := '[실사대상기본 법인 기존 고객 대상 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	        /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 신규 고객 대상 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.22';
                v_btch_step_nm := '[실사대상기본 법인 신규 고객 대상 생성 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
               FOR v_new_corp IN cur_new_corp LOOP
	        
                    /**고객번호*/
                    v_ddlg_view.CUST_NO               := v_new_corp.CUST_NO                    ;
                    /**국가코드*/
                    v_ddlg_view.CNTRY_CD              := v_new_corp.CNTRY_CD                   ;
                    /**최근개설한 계좌번호*/
                    v_ddlg_view.LST_ACC_NO            := v_new_corp.LST_ACC_NO                 ;
                    /**관리지점*/
                    v_ddlg_view.DDLG_BRCH_CD          := v_new_corp.DDLG_BRCH_CD               ;
                    /**직전실사지점코드*/
                    v_ddlg_view.PRV_DDLG_BRCH_CD      := v_new_corp.PRV_DDLG_BRCH_CD           ;
                    /**실사담당자*/
                    v_ddlg_view.DDLG_MG_EMP          := v_new_corp.DDLG_MG_EMP                 ;
                    /**직전실사담당자**/
                    v_ddlg_view.PRV_DDLG_MG_EMP      := v_new_corp.PRV_DDLG_MG_EMP             ; 
                    /**실사지점변경여부*/
                    v_ddlg_view.DDLG_BRCH_CHG_YN      := v_new_corp.DDLG_BRCH_CHG_YN           ;
                    /**개인법인구분코드*/
                    v_ddlg_view.CUST_KIND             := v_new_corp.CUST_KIND                  ;
                    /**신규기존구분코드*/
                    v_ddlg_view.NW_PRX_YN             := v_new_corp.NW_PRX_YN                  ;
                    /**잔액기준일자*/
                    v_ddlg_view.RMND_BS_DT            := v_new_corp.RMND_BS_DT                 ;
                    /**계좌평가잔액*/
                    v_ddlg_view.ACT_EVL_RMND          := v_new_corp.ACT_EVL_RMND               ;
                    /**이자수익금액*/
                    v_ddlg_view.INT_ERN_AMT           := v_new_corp.INT_ERN_AMT                ;
                    /**배당수익금액*/
                    v_ddlg_view.DVD_ERN_AMT           := v_new_corp.DVD_ERN_AMT                ;
                    /**기타수익금액*/
                    v_ddlg_view.ETC_ERN_AMT           := v_new_corp.ETC_ERN_AMT                ;
                    /**자산매각상환금액*/
                    v_ddlg_view.ASST_SLN_RDP_AMT      := v_new_corp.ASST_SLN_RDP_AMT           ;
                    /**통화코드*/
                    v_ddlg_view.CRCD                  := v_new_corp.CRCD                       ;
                    /**계좌평가외화잔액*/
                    v_ddlg_view.ACT_EVL_FRCR_RMND     := v_new_corp.ACT_EVL_FRCR_RMND          ;
                    /**이자수익외화잔액*/
                    v_ddlg_view.INT_ERN_FRCR_AMT      := v_new_corp.INT_ERN_FRCR_AMT           ;
                    /**배당수익외화잔액*/
                    v_ddlg_view.DVD_ERN_FRCR_AMT      := v_new_corp.DVD_ERN_FRCR_AMT           ;
                    /**기타수익외화잔액*/
                    v_ddlg_view.ETC_ERN_FRCR_AMT      := v_new_corp.ETC_ERN_FRCR_AMT           ;
                    /**자산매각상환외화잔액*/
                    v_ddlg_view.ASST_SLN_RDP_FRCR_AMT := v_new_corp.ASST_SLN_RDP_FRCR_AMT      ;
                    /**마감일자*/
                    v_ddlg_view.CLSN_DT               := v_new_corp.CLSN_DT                    ;
                    /**마감처리사원번호*/
                    v_ddlg_view.CLSN_PRCS_EMPNO       := v_new_corp.CLSN_PRCS_EMPNO            ;
                    /**마감여부*/
                    v_ddlg_view.CLSN_YN               := v_new_corp.CLSN_YN                    ;
                    
                    /**본인확인서 보고여부*/
                    v_due_rpt_yn := NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(v_new_corp.CUST_NO, v_new_corp.CUST_KIND);
                    
                    /**실사대상여부*/
                    v_ddlg_view.DDLG_OBJ_YN           := 'Y'                                   ;
	        
                    /**소액/신규 대상자는 본인확인서만 작성하면 실사완료*/
                    IF v_new_corp.CUST_DUE_EXISTS = 'Y' THEN
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'N'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '1';
                        
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '2'                                   ;
                        
                        
                        /**실사완료일자*/
                        IF TRIM(v_new_corp.DDLG_CPLT_DT) IS NULL THEN
                            v_ddlg_view.DDLG_CPLT_DT     := TO_CHAR(SYSDATE, 'YYYYMMDD')          ;
                        ELSE
                            v_ddlg_view.DDLG_CPLT_DT     := v_new_corp.DDLG_CPLT_DT          ;
                        END IF;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'Y'                                  ;
                        
                        ELSE
                        /**실사대상여부*/
                        v_ddlg_view.DDLG_OBJ_YN       := 'Y'                                   ;
                        
                        /**
                        * 확인서제출구분코드
                        * 0:확인서제출필요
                        * 1:확인서제출
                        */
                        v_ddlg_view.CNWR_PSN_DSCD     := '0';
                        /**
                        * 실사완료구분코드
                        * 0:미진행
                        * 1:진행중
                        * 2:진행완료
                        */
                        v_ddlg_view.DDLG_CPLT_DSCD                := '0'                                   ;
                        /**실사완료일자*/
                        v_ddlg_view.DDLG_CPLT_DT      := NULL                                 ;
                        /**실사완료여부 */
                        v_ddlg_view.DDLG_CPLT_YN      := 'N'                                  ;
                    
                    END IF;
	        
                    /**
                    * 계좌금액구분코드
                    * 0:없음
                    * 1:소액
                    * 2:고액
                    */
                    v_ddlg_view.ACT_AMT_DSCD          := v_new_corp.ACT_AMT_DSCD             ;
                    
                    /**
                    * 전산확인 구분코드
                    * 0:없음
                    * 1:USI미발견
                    * 2:USI발견
                    */
                    IF v_new_corp.CBC_CNFM_DSCD = 'Y' THEN
                        v_ddlg_view.CBC_CNFM_DSCD         := '2'                                ;
                    ELSE
                        v_ddlg_view.CBC_CNFM_DSCD         := '1'                                ;
                    END IF;
                    
                    /**
                    * 문서확인 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.DCM_CNFM_DSCD         := v_new_corp.DCM_CNFM_DSCD              ;
                    
                    /**
                    * 고객관련의견 구분코드
                    * 0:확인불필요
                    * 1:확인필요
                    */
                    v_ddlg_view.CUST_RTL_OPNN_DSCD    := v_new_corp.CUST_RTL_OPNN_DSCD         ;
                    
                    IF v_due_rpt_yn = 'Y' THEN
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '1'                                ;
                    ELSE
                        /**
                        * 실사결과구분코드
                        * 0:비보고
                        * 1:보고대상
                        * 2:비협조자
                        * 9:해당없음
                        */
                        v_ddlg_view.DDLG_RSL_DSCD       := '0'                                ;
                    END IF;
                    
                    /**문서확인존재여부*/
                    v_ddlg_view.DCM_CNFM_XST_YN       := v_new_corp.DCM_CNFM_XST_YN         ;
                    /**고객관련 의견존재여부*/
                    v_ddlg_view.CUST_RLT_OPNN_XST_YN  := v_new_corp.CUST_RLT_OPNN_XST_YN    ;
                    
                    /**보고대상여부*/
                    v_ddlg_view.RPT_OBJ_YN            := v_due_rpt_yn                       ;
                    
                    /**
                    *보고대상 구분코드
                    * 00:비보고대상
                    * 01:보고대상
                    * 02:비협조
                    */
                    v_ddlg_view.RPT_OBJ_DSCD          := v_new_corp.RPT_OBJ_DSCD          ;
                    
                    IF v_new_corp.CLSN_YN  = 'Y' THEN
                        /**
                        * 비협조자 조건 본인확인서 쓰지 않고 최초 접촉일이 3개월 이상 고객인 경우 그리고 실사제외 신청을 하지 않은 경우
                        */
                        IF v_new_corp.CUST_DUE_EXISTS = 'N' AND v_new_corp.DDLG_XCN_RQS_STCD NOT IN ('04') THEN
                            IF v_new_corp.CNTC_RGS_DT < TO_CHAR(ADD_MONTHS(TO_DATE(v_new_corp.CLSN_DT, 'YYYYMMDD'), -3), 'YYYYMMDD') THEN
                                v_ddlg_view.RPT_OBJ_DSCD          := '02'          ;     
                            END IF;
                        END IF;
                    END IF;
	        
                    /**
                    * 실사제외신청상태코드
                    * 00:없음
                    * 01:신청등록
                    * 02:결재중
                    * 03:반려
                    * 04:완료
                    */
                    v_ddlg_view.DDLG_XCN_RQS_STCD   := v_new_corp.DDLG_XCN_RQS_STCD          ;
                    /**실사제외신청일자*/
                    v_ddlg_view.DDLG_XCN_RQS_DT     := v_new_corp.DDLG_XCN_RQS_DT            ;
                    /**실사제외처리일자*/
                    v_ddlg_view.DDLG_XCN_PRCS_DT    := v_new_corp.DDLG_XCN_PRCS_DT           ;
	        
                    INSERT INTO TB_GD_M_DDLG NOLOGGING( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CUST_NO
                                                      , CNTRY_CD
                                                      , LST_ACC_NO
                                                      , DDLG_BRCH_CD
                                                      , PRV_DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , PRV_DDLG_MG_EMP
                                                      , DDLG_BRCH_CHG_YN
                                                      , CUST_KIND
                                                      , NW_PRX_YN
                                                      , RMND_BS_DT
                                                      , ACT_EVL_RMND
                                                      , INT_ERN_AMT
                                                      , DVD_ERN_AMT
                                                      , ETC_ERN_AMT
                                                      , ASST_SLN_RDP_AMT
                                                      , CRCD
                                                      , ACT_EVL_FRCR_RMND
                                                      , INT_ERN_FRCR_AMT
                                                      , DVD_ERN_FRCR_AMT
                                                      , ETC_ERN_FRCR_AMT
                                                      , ASST_SLN_RDP_FRCR_AMT
                                                      , CLSN_DT
                                                      , CLSN_PRCS_EMPNO
                                                      , CLSN_YN
                                                      , DDLG_OBJ_YN
                                                      , ACT_AMT_DSCD
                                                      , CBC_CNFM_DSCD
                                                      , DCM_CNFM_DSCD
                                                      , CUST_RTL_OPNN_DSCD
                                                      , CNWR_PSN_DSCD
                                                      , DDLG_CPLT_DSCD
                                                      , DDLG_RSL_DSCD
                                                      , DDLG_CPLT_DT
                                                      , DDLG_CPLT_YN
                                                      , DCM_CNFM_XST_YN
                                                      , CUST_RLT_OPNN_XST_YN
                                                      , RPT_OBJ_YN
                                                      , RPT_OBJ_DSCD
                                                      , DDLG_XCN_RQS_STCD
                                                      , DDLG_XCN_RQS_DT
                                                      , DDLG_XCN_PRCS_DT
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      ) VALUES (in_rpt_ym
                                                               , in_rpt_trty_dscd
                                                               , v_ddlg_view.CUST_NO
                                                               , v_ddlg_view.CNTRY_CD
                                                               , v_ddlg_view.LST_ACC_NO
                                                               , v_ddlg_view.DDLG_BRCH_CD
                                                               , v_ddlg_view.PRV_DDLG_BRCH_CD
                                                               , v_ddlg_view.DDLG_MG_EMP
                                                               , v_ddlg_view.PRV_DDLG_MG_EMP
                                                               , v_ddlg_view.DDLG_BRCH_CHG_YN
                                                               , v_ddlg_view.CUST_KIND
                                                               , v_ddlg_view.NW_PRX_YN
                                                               , v_ddlg_view.RMND_BS_DT
                                                               , v_ddlg_view.ACT_EVL_RMND
                                                               , v_ddlg_view.INT_ERN_AMT
                                                               , v_ddlg_view.DVD_ERN_AMT
                                                               , v_ddlg_view.ETC_ERN_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_AMT
                                                               , v_ddlg_view.CRCD
                                                               , v_ddlg_view.ACT_EVL_FRCR_RMND
                                                               , v_ddlg_view.INT_ERN_FRCR_AMT
                                                               , v_ddlg_view.DVD_ERN_FRCR_AMT
                                                               , v_ddlg_view.ETC_ERN_FRCR_AMT
                                                               , v_ddlg_view.ASST_SLN_RDP_FRCR_AMT
                                                               , v_ddlg_view.CLSN_DT
                                                               , v_ddlg_view.CLSN_PRCS_EMPNO
                                                               , v_ddlg_view.CLSN_YN
                                                               , v_ddlg_view.DDLG_OBJ_YN
                                                               , v_ddlg_view.ACT_AMT_DSCD
                                                               , v_ddlg_view.CBC_CNFM_DSCD
                                                               , v_ddlg_view.DCM_CNFM_DSCD
                                                               , v_ddlg_view.CUST_RTL_OPNN_DSCD
                                                               , v_ddlg_view.CNWR_PSN_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DSCD
                                                               , v_ddlg_view.DDLG_RSL_DSCD
                                                               , v_ddlg_view.DDLG_CPLT_DT
                                                               , v_ddlg_view.DDLG_CPLT_YN
                                                               , v_ddlg_view.DCM_CNFM_XST_YN
                                                               , v_ddlg_view.CUST_RLT_OPNN_XST_YN
                                                               , v_ddlg_view.RPT_OBJ_YN
                                                               , v_ddlg_view.RPT_OBJ_DSCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_STCD
                                                               , v_ddlg_view.DDLG_XCN_RQS_DT
                                                               , v_ddlg_view.DDLG_XCN_PRCS_DT
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               , 'BATCH1'
                                                               , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                               );

                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);	        
                    COMMIT;
                  
                    IF v_new_corp.FOR_DUE_EXISTS = 'Y' THEN          
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.FOR_DUE_EXISTS
                                                           , '10'
                                                           , '외국인 본인확인서제출 여부'
                                                           );
                    END IF;
                    
                    IF v_new_corp.CNTRY_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CNTRY_CD_EXISTS
                                                           , '20'
                                                           , '고객국가코드 '
                                                           );
                    END IF; 
	        
                    IF v_new_corp.CNTRY_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CNTRY_KND_EXISTS
                                                           , '21'
                                                           , '내외국인구분 여부'
                                                           );
                    END IF;
	        
                
                    IF v_new_corp.CDD_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_NAT_CD_EXISTS
                                                           , '22'
                                                           , 'CDD 국가코드'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_REAL_POSN_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_REAL_POSN_NATN_EXISTS
                                                           , '23'
                                                           , 'CDD 실소유자국적 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_REP_FRGNER_NATN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_REP_FRGNER_NATN_EXISTS
                                                           , '24'
                                                           , 'CDD 대표자 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_ABRD_RES_YN_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_ABRD_RES_YN_EXISTS
                                                           , '25'
                                                           , 'CDD 해외거주'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_ABRD_RES_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_ABRD_RES_NAT_CD_EXISTS
                                                           , '26'
                                                           , 'CDD 해외거주국가코드'
                                                           );
                    END IF;
	        
	            IF v_new_corp.CUST_KND_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CUST_KND_EXISTS
                                                           , '27'
                                                           , '고객구분코드가 재외국민 또는 외국인'
                                                           );
                    END IF;
		    
                    IF v_new_corp.NM_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.NM_ENG_EXISTS
                                                           , '40'
                                                           , '한글이름에 영문으로 작성'
                                                           );
                    END IF;
                    
                    IF v_new_corp.NM_LENGTH_EXISTS = 'Y' THEN      
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.NM_LENGTH_EXISTS
                                                           , '41'
                                                           , '한글이 이름이 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_FRGN_ENG_NM_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_FRGN_ENG_NM_EXISTS
                                                           , '42'
                                                           , 'CDD 외국인영문이름 존재'
                                                           );
                    END IF;
                
	        
                    IF v_new_corp.CDD_REAL_POSN_ENG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_REAL_POSN_ENG_EXISTS
                                                           , '43'
                                                           , 'CDD 실소자확인성명 영문'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_REAL_POSN_LENGTH_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_REAL_POSN_LENGTH_EXISTS
                                                           , '44'
                                                           , 'CDD 실소자확인성명 4자 이상'
                                                           );
                    END IF;
	        
                    IF v_new_corp.ENG_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.ENG_ADDR_EXISTS
                                                           , '50'
                                                           , '영문주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_new_corp.HOME_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.HOME_ADDR_EXISTS
                                                           , '51'
                                                           , '집주소 한글포함 여부'
                                                           );
                    END IF;
                    
                    IF v_new_corp.OFFICE_ADDR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.OFFICE_ADDR_EXISTS
                                                           , '52'
                                                           , '사무실주소 한글포함 여부'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_FRGN_ATL_ADR_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_FRGN_ATL_ADR_EXISTS
                                                           , '53'
                                                           , 'CDD 외국인실제거주 주소'
                                                           );
                    END IF;
	        
                    IF v_new_corp.LST_FLG_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.LST_FLG_EXISTS
                                                           , '60'
                                                           , '상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_new_corp.LST_FLG_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.LST_FLG_EXISTS
                                                           , '61'
                                                           , '비상장여부 체크'
                                                           );
                    END IF;
	        
                    IF v_new_corp.FNDA_EXISTS = 'M' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.FNDA_EXISTS
                                                           , '62'
                                                           , '비상장 설립일자 체크'
                                                           );
                    END IF;
	        
                    IF v_new_corp.FNDA_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.FNDA_EXISTS
                                                           , '63'
                                                           , '비상장회사 설리일자 초과'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_OFCE_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_OFCE_NAT_CD_EXISTS
                                                           , '64'
                                                           , 'CDD 사업장국적코드 외국국적'
                                                           );
                    END IF;
	        
                    IF v_new_corp.CDD_MAIN_NAT_CD_EXISTS = 'Y' THEN
                        NEW_FATCA_CRS_BATCH.CREATE_DDLG_CBC( in_rpt_ym
                                                           , v_ddlg_view.CUST_NO
                                                           , v_new_corp.CDD_MAIN_NAT_CD_EXISTS
                                                           , '65'
                                                           , 'CDD 본점국적코드 외국국적'
                                                           );
                    END IF;
	        
                END LOOP;

                /*-------------------------------------------------------------------------------------------------------------
                *[실사대상기본 법인 신규 고객 대상 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.23';
                v_btch_step_nm := '[실사대상기본 법인 신규 고객 대상 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	    END IF;


	    /*-------------------------------------------------------------------------------------------------------------
            *[실사대상기본 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[실사대상기본 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
		v_btch_prgm_step := '9_END';
                v_rmks     := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
    END;

    PROCEDURE CREATE_DDLG_CBC( in_rpt_ym                    IN VARCHAR2
                             , in_cust_no                   IN VARCHAR2
                             , in_asm_xst_yn                IN VARCHAR2
                             , in_ddlg_cbc_asm_dscd         IN VARCHAR2
                             , in_ddlg_cbc_asm_cts          IN VARCHAR2 
                             ) IS
        /******************************************************************************
        NAME     : CREATE_XCP_CRP
        PURPOSE  : FATCA실사전산내역 저장
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/

        BEGIN
	
            INSERT INTO TB_GD_L_DDLG_CBC NOLOGGING (RPT_YM
                                                   , CUST_NO
                                                   , SNO
                                                   , DDLG_CBC_ASM_XST_YN
                                                   , DDLG_CBC_ASM_DSCD
                                                   , DDLG_CBC_ASM_CTS
                                                   , FST_ID
                                                   , FST_DT
                                                   , LT_ID
                                                   , LT_DT
                                                   ) VALUES (in_rpt_ym
                                                            , in_cust_no
                                                            , (SELECT NVL(MAX(SNO), 0) + 1
                                                               FROM TB_GD_L_DDLG_CBC A1
                                                               WHERE A1.RPT_YM = in_rpt_ym
                                                               AND A1.CUST_NO = in_cust_no
                                                              )
                                                            , in_asm_xst_yn
                                                            , in_ddlg_cbc_asm_dscd
                                                            , in_ddlg_cbc_asm_cts
                                                            , 'BATCH1'
                                                            , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                            , 'BATCH1'
                                                            , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
                                                            );
      
     

        EXCEPTION 
            WHEN OTHERS THEN
                ROLLBACK;
    END;

    PROCEDURE CREATE_RPT_PRV_CRP(  in_rpt_ym        IN VARCHAR2
                                , in_rpt_trty_dscd  IN VARCHAR2
                                , in_input_dscd     IN VARCHAR2
                                , out_msg_cd        OUT VARCHAR2
                                , out_msg           OUT VARCHAR2
                                ) IS
        /******************************************************************************
        NAME     : CREATE_RPT_PRV_CRP
        PURPOSE  : 보고대상/계좌기본 생성 배치
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        
        /**예외 이름 선언*/
        define_user_error EXCEPTION;
        
        v_backup_ym                                                       VARCHAR2(6)                                       ; /**실사기본 백업 보고년도 */
        
        /**실가시기본관리 테이블 변수*/
        v_rmnd_bs_dt                                                    TB_GD_M_DDLG_BS.RMND_BS_DT%TYPE                     ;
        v_ddlg_st_dt                                                    TB_GD_M_DDLG_BS.DDLG_ST_DT%TYPE                     ;
        v_rprt_clsn_yn                                                  TB_GD_M_DDLG_BS.RPRT_CLSN_YN%TYPE                   ;
                                                                        
        v_temp_cnt1                                                     NUMBER(10)                         DEFAULT  0       ;
        v_trty_cnt                                                      NUMBER(2)                          DEFAULT  0       ;

    CURSOR cur_rpt_acno IS          
            SELECT RPT_YM
                 , RPT_TRTY_DSCD
                 , CNTRY_CD
                 , CUST_NO
                 , ACC_NO
                 , LGRTP_CD
                 , MIDTP_CD
                 , SMTP_CD
                 , DETL_TP_CD
                 , PRD_DSCD
                 , CRCD
                 , ACT_EVL_FRCR_RMND
                 , INT_ERN_FRCR_AMT
                 , DVD_ERN_FRCR_AMT
                 , ETC_ERN_FRCR_AMT
                 , ASST_SLN_RDP_FRCR_AMT
                 , RPT_YN
                 , ACC_STAT
                 , FST_ID
                 , FST_DT
                 , LT_ID
                 , LT_DT
            FROM (SELECT C1.RPT_YM
                       , C1.RPT_TRTY_DSCD
                       , C1.CNTRY_CD
                       , C1.CUST_NO
                       , C1.ACC_NO
                       , '00'                                                                      AS LGRTP_CD
                       , '00'                                                                      AS MIDTP_CD
                       , '00'                                                                      AS SMTP_CD
                       , '00'                                                                      AS DETL_TP_CD
                       , 'GDS'                                                                     AS PRD_DSCD
                       , C1.CRCD
                       , SUM(C1.ACT_EVL_FRCR_RMND)                                                    AS ACT_EVL_FRCR_RMND
                       , SUM(C1.INT_ERN_FRCR_AMT)                                                     AS INT_ERN_FRCR_AMT
                       , SUM(C1.DVD_ERN_FRCR_AMT)                                                     AS DVD_ERN_FRCR_AMT
                       , SUM(C1.ETC_ERN_FRCR_AMT)                                                     AS ETC_ERN_FRCR_AMT
                       , SUM(C1.ASST_SLN_RDP_FRCR_AMT)                                                AS ASST_SLN_RDP_FRCR_AMT
                       , 'Y'                                                                       AS RPT_YN
                       , C2.ACC_STAT
                       , 'BATCH'                                                                   AS FST_ID
                       , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                      AS FST_DT
                       , 'BATCH'                                                                   AS LT_ID
                       , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                      AS LT_DT 
                  FROM (SELECT B1.RPT_YM
                             , B1.RPT_TRTY_DSCD
                             , B1.CNTRY_CD
                             --, B1.CUST_NO
                             , B2.BS_CUST_NO                                                       AS CUST_NO  /**대표고객번호로 해서 파일 만들 때 고객번호 조인만 함.*/
                             , B3.ACC_NO
                             , B3.LGRTP_CD
                             , B3.MIDTP_CD
                             , B3.SMTP_CD
                             , B3.DETL_TP_CD
                             , B3.PRD_DSCD
                             , B3.CRCD
                             , B3.ACT_EVL_FRCR_RMND
                             , B3.INT_ERN_FRCR_AMT
                             , B3.DVD_ERN_FRCR_AMT
                             , B3.ETC_ERN_FRCR_AMT
                             , B3.ASST_SLN_RDP_FRCR_AMT    
                        FROM CRS.TB_GD_M_RPT_PRV B1
                           , (SELECT /*+ full(A1) */ A1.CUST_NO
                                   , A1.CUST_NO                                                    AS BS_CUST_NO    
                              FROM CRS.TB_GD_M_DDLG A1
                                 , CRS.TB_GD_M_SMPR_CUST A2
                              WHERE A1.RPT_YM = in_rpt_ym
                                AND A1.RPT_YM = A2.RPT_YM(+)
                                AND A1.CUST_NO = A2.CUST_NO(+)
                                AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                AND A2.CUST_NO IS NULL
                              UNION ALL
                              SELECT A2.CUST_NO
                                   , A2.BS_CUST_NO  
                              FROM CRS.TB_GD_M_DDLG A1
                                 , CRS.TB_GD_M_SMPR_CUST A2
                              WHERE A1.RPT_YM = in_rpt_ym
                                AND A1.RPT_YM = A2.RPT_YM
                                AND A1.CUST_NO = A2.CUST_NO
                                AND A1.RPT_OBJ_DSCD IN ('01', '02')
                             ) B2
                           , CRS.TB_GD_D_ACT B3
                           , CRS.TB_GD_MAT_PRD B4   
                        WHERE B1.RPT_YM = in_rpt_ym
                          AND B1.RPT_TRTY_DSCD = in_rpt_trty_dscd 
                          AND B1.CUST_NO = B2.BS_CUST_NO
                          AND B1.RPT_YM = B3.RPT_YM
                          AND B2.CUST_NO = B3.CUST_NO
                          AND B3.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd) /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                          AND B3.RPT_YM = B4.RPT_YM
                          AND B4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND B3.LGRTP_CD = B4.LGRTP_CD
                          AND B3.MIDTP_CD = B4.MIDTP_CD
                          AND B3.SMTP_CD = B4.SMTP_CD
                          AND B3.DETL_TP_CD = B4.DETL_TP_CD
                          AND B3.PRD_DSCD = B4.PRD_DSCD
                          AND B4.RPT_YN= 'Y'
                        UNION ALL
                        SELECT  B1.RPT_YM
                             , B1.RPT_TRTY_DSCD
                             , B1.CNTRY_CD
                                --, B1.CUST_NO
                             , B2.BS_CUST_NO                                                          AS CUST_NO  /**대표고객번호로 해서 파일 만들 때 고객번호 조인만 함.*/
                             , B3.ACC_NO
                             , B3.LGRTP_CD
                             , B3.MIDTP_CD
                             , B3.SMTP_CD
                             , B3.DETL_TP_CD
                             , B3.PRD_DSCD
                             , B3.CRCD
                             , B3.ACT_EVL_FRCR_RMND
                             , B3.INT_ERN_FRCR_AMT
                             , B3.DVD_ERN_FRCR_AMT
                             , B3.ETC_ERN_FRCR_AMT
                             , B3.ASST_SLN_RDP_FRCR_AMT  
                        FROM CRS.TB_GD_M_RPT_CRP B1
                           , (SELECT /*+ full(A1) */ A1.CUST_NO
                                   , A1.CUST_NO                                                       AS BS_CUST_NO    
                              FROM CRS.TB_GD_M_DDLG A1
                                 , CRS.TB_GD_M_SMPR_CUST A2
                              WHERE A1.RPT_YM = in_rpt_ym
                                AND A1.RPT_YM = A2.RPT_YM(+)
                                AND A1.CUST_NO = A2.CUST_NO(+)
                                AND A1.RPT_OBJ_DSCD IN ('01', '02')
                                AND A2.CUST_NO IS NULL
                              UNION ALL
                              SELECT A2.CUST_NO
                                   , A2.BS_CUST_NO  
                              FROM CRS.TB_GD_M_DDLG A1
                                 , CRS.TB_GD_M_SMPR_CUST A2
                              WHERE A1.RPT_YM = in_rpt_ym
                                AND A1.RPT_YM = A2.RPT_YM
                                AND A1.CUST_NO = A2.CUST_NO
                                AND A1.RPT_OBJ_DSCD IN ('01', '02')
                             ) B2
                           , CRS.TB_GD_D_ACT B3
                           , CRS.TB_GD_MAT_PRD B4   
                        WHERE B1.RPT_YM = in_rpt_ym
                          AND B1.RPT_TRTY_DSCD = in_rpt_trty_dscd 
                          AND B1.CUST_NO = B2.BS_CUST_NO
                          AND B1.RPT_YM = B3.RPT_YM
                          AND B2.CUST_NO = B3.CUST_NO
                          AND B3.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd) /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                          AND B3.RPT_YM = B4.RPT_YM
                          AND B4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND B3.LGRTP_CD = B4.LGRTP_CD
                          AND B3.MIDTP_CD = B4.MIDTP_CD
                          AND B3.SMTP_CD = B4.SMTP_CD
                          AND B3.DETL_TP_CD = B4.DETL_TP_CD
                          AND B3.PRD_DSCD = B4.PRD_DSCD
                          AND B4.RPT_YN= 'Y'
                       ) C1
                     , CRS.TB_GD_M_ACT C2
                  WHERE C2.RPT_YM = in_rpt_ym
                    AND C2.RPT_TRTY_DSCD = DECODE(v_trty_cnt, 1, '01', in_rpt_trty_dscd) /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
                    AND C1.CUST_NO = C2.CUST_NO
                    AND C1.ACC_NO = C2.ACC_NO
                  GROUP BY C1.RPT_YM, C1.RPT_TRTY_DSCD, C1.CNTRY_CD, C1.CUST_NO, C1.ACC_NO, C1.CRCD, C2.ACC_STAT   
                ) D1
            ;

        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
	    v_btch_prgm_id := 'CREATE_RPT_PRV_CRP';
            v_btch_prgm_nm:= '보고대상/계좌기본 생성';
            v_btch_prgm_step := '0_START';
	    v_btch_step_nm := '[변수 셋팅]';
	    v_strt_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            v_rmks     := NULL;
            out_msg    := ' ';
            v_backup_ym := '999906';

            SELECT NVL(MAX(SNO), 0) + 1 AS SNO
                 INTO
                   v_sno
            FROM CRS.TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

           /*-----------------------------------------------------------------------------------------------------------
            *기준일 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.01';
	    v_btch_step_nm := '[기준일 셋팅]';
            
            IF in_rpt_ym = '' OR in_rpt_ym IS NULL THEN
                v_stts_cod := '10';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_ym)) != 6 THEN
                v_stts_cod := '11';
                v_rmks    := '보고년월값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF in_rpt_trty_dscd = '' OR in_rpt_trty_dscd IS NULL THEN
                v_stts_cod := '12';
                out_msg    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            IF LENGTH(TRIM(in_rpt_trty_dscd)) != 2 THEN
                v_stts_cod := '13';
                v_rmks    := '보고조약구분코드값 오류입니다.';
                RAISE define_user_error;
            END IF;
            
            BEGIN
              SELECT A.RMND_BS_DT
                   , A.DDLG_ST_DT
                   , A.RPRT_CLSN_YN
               INTO
                     v_rmnd_bs_dt
                   , v_ddlg_st_dt
                   , v_rprt_clsn_yn
              FROM TB_GD_M_DDLG_BS A
              WHERE A.RPT_YM = in_rpt_ym
                AND A.RPT_TRTY_DSCD = in_rpt_trty_dscd;
            
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  v_stts_cod := '20';
                  v_rmks    := '실사기준기본 데이타가 존재 하지 않습니다.';
              RAISE define_user_error;
            END;
            
            /**실사시작일자 전에 실행*/
            IF v_rprt_clsn_yn = 'Y' THEN
                v_stts_cod := '21';
                v_rmks    := '보고서마감를 하였습니다. 마감해지 후 배치를 실행하세요.';
                RAISE define_user_error;
            END IF;


            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            

            SELECT COUNT(0)
                 INTO 
                   v_temp_cnt1
            FROM TB_GD_M_DDLG A1
            WHERE A1.RPT_YM = in_rpt_ym
              AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
              AND A1.CLSN_YN = 'N'
              AND ROWNUM = 1;
            
            
            IF v_temp_cnt1 > 0 THEN
                v_stts_cod := '22';
                v_rmks    := '실사기본에 마감하지 않은 데이타가 존재합니다.';
                RAISE define_user_error;
            END IF;
            
            
            /**환율과 잔액기준일자 다른 경우 계좌정보*/
            SELECT COUNT(0)
                 INTO
                   v_trty_cnt
            FROM (SELECT DISTINCT RMND_BS_DT
                       , BS_EXRT
                  FROM TB_GD_M_DDLG_BS A
                  WHERE A.RPT_YM = in_rpt_ym
                 ) B;


            IF in_input_dscd = 'I' THEN

	        /*-------------------------------------------------------------------------------------------------------------
                *[보고개인기본 배치 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.02';
                v_btch_step_nm := '[보고개인기본 백업 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                DELETE FROM TB_GD_M_RPT_PRV
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;

                DELETE FROM TB_GD_M_RPT_CRP
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;

                COMMIT;

                INSERT INTO TB_GD_M_RPT_PRV NOLOGGING (  RPT_YM
                                                       , RPT_TRTY_DSCD
                                                       , CNTRY_CD
                                                       , CUST_NO
                                                       , ACP_DT
                                                       , NW_PRX_YN
                                                       , CUST_NM
                                                       , BIRTH_DT
                                                       , CUST_FS_NM
                                                       , CUST_LS_NM
                                                       , OSA_ADR
                                                       , OSA_ADR_CNTRY_CD
                                                       , RPT_OBJ_DSCD
                                                       , TIN_NO
                                                       , RPT_XCN_YN
                                                       , RMK
                                                       , DDLG_BRCH_CD 
                                                       , DDLG_MG_EMP
                                                       , FST_ID
                                                       , FST_DT
                                                       , LT_ID
                                                       , LT_DT
                                                      )(SELECT v_backup_ym  AS RPT_YM
                                                             , RPT_TRTY_DSCD
                                                             , CNTRY_CD
                                                             , CUST_NO
                                                             , ACP_DT
                                                             , NW_PRX_YN
                                                             , CUST_NM
                                                             , BIRTH_DT
                                                             , CUST_FS_NM
                                                             , CUST_LS_NM
                                                             , OSA_ADR
                                                             , OSA_ADR_CNTRY_CD
                                                             , RPT_OBJ_DSCD
                                                             , TIN_NO
                                                             , RPT_XCN_YN
                                                             , RMK
                                                             , DDLG_BRCH_CD 
                                                             , DDLG_MG_EMP
                                                             , FST_ID
                                                             , FST_DT
                                                             , LT_ID
                                                             , LT_DT
                                                        FROM TB_GD_M_RPT_PRV A1
                                                        WHERE RPT_YM = in_rpt_ym
                                                          AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                       )
                ;
                
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

	        /*-------------------------------------------------------------------------------------------------------------
                *[보고개인기본 배치 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.03';
                v_btch_step_nm := '[보고개인기본 백업 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


	        /*-------------------------------------------------------------------------------------------------------------
                *[보고법인기본 배치 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.04';
                v_btch_step_nm := '[보고법인기본 백업 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
               
                INSERT INTO TB_GD_M_RPT_CRP NOLOGGING ( RPT_YM
                                                      , CUST_NO
                                                      , RPT_TRTY_DSCD
                                                      , CNTRY_CD
                                                      , ACP_DT
                                                      , NW_PRX_YN
                                                      , CUST_NM
                                                      , CUST_ENG_NM
                                                      , CRP_DSCD
                                                      , OSA_ADR
                                                      , OSA_ADR_CNTRY_CD
                                                      , RPT_OBJ_DSCD
                                                      , TIN_NO
                                                      , RPT_XCN_YN
                                                      , RMK
                                                      , DDLG_BRCH_CD 
                                                      , DDLG_MG_EMP
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                    )(SELECT v_backup_ym  AS RPT_YM
                                                           , CUST_NO
                                                           , RPT_TRTY_DSCD
                                                           , CNTRY_CD
                                                           , ACP_DT
                                                           , NW_PRX_YN
                                                           , CUST_NM
                                                           , CUST_ENG_NM
                                                           , CRP_DSCD
                                                           , OSA_ADR
                                                           , OSA_ADR_CNTRY_CD
                                                           , RPT_OBJ_DSCD
                                                           , TIN_NO
                                                           , RPT_XCN_YN
                                                           , RMK
                                                           , DDLG_BRCH_CD 
                                                           , DDLG_MG_EMP
                                                           , FST_ID
                                                           , FST_DT
                                                           , LT_ID
                                                           , LT_DT
                                                      FROM TB_GD_M_RPT_CRP A1
                                                      WHERE RPT_YM = in_rpt_ym
                                                        AND RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                     );
						     
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;

	        /*-------------------------------------------------------------------------------------------------------------
                *[보고법인기본 배치 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.05';
                v_btch_step_nm := '[보고법인기본 백업 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

	    END IF;

            /*-------------------------------------------------------------------------------------------------------------
            * [보고개인기본 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.06';
	    v_btch_step_nm := '[보고개인기본 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_RPT_PRV NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            v_btch_cnt := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[보고개인기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.07';
            v_btch_step_nm := '[보고개인기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /*-------------------------------------------------------------------------------------------------------------
            * [보고법인기본 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.08';
	    v_btch_step_nm := '[보고법인기본 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_RPT_CRP NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            v_btch_cnt := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[보고계좌기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.09';
            v_btch_step_nm := '[보고계좌기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	    
            /*-------------------------------------------------------------------------------------------------------------
            * [보고계좌기본 삭제 시작]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.10';
	    v_btch_step_nm := '[보고계좌기본 삭제 시작]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            DELETE FROM CRS.TB_GD_M_RPT_ACNO NOLOGGING
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            v_btch_cnt := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            /*-------------------------------------------------------------------------------------------------------------
            *[보고계좌기본 삭제 종료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '1.11';
            v_btch_step_nm := '[보고계좌기본 삭제 종료]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            IF in_input_dscd = 'I' THEN

                /*-------------------------------------------------------------------------------------------------------------
                * [보고개인기본 비협조자 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.12';
	        v_btch_step_nm := '[보고개인기본 비협조자 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                INSERT INTO TB_GD_M_RPT_PRV NOLOGGING ( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CNTRY_CD
                                                      , CUST_NO
                                                      , ACP_DT
                                                      , NW_PRX_YN
                                                      , CUST_NM
                                                      , BIRTH_DT
                                                      , CUST_FS_NM
                                                      , CUST_LS_NM
                                                      , OSA_ADR
                                                      , OSA_ADR_CNTRY_CD
                                                      , RPT_OBJ_DSCD
                                                      , TIN_NO
                                                      , RPT_XCN_YN
                                                      , RMK
                                                      , DDLG_BRCH_CD 
                                                      , DDLG_MG_EMP
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      )SELECT B1.RPT_YM
                                                            , B2.RPT_TRTY_DSCD
                                                            , B1.CUST_NO
                                                            , B1.CNTRY_CD
                                                            , B1.ACP_DT
                                                            , B1.NW_PRX_YN
                                                            , B1.CUST_NM
                                                            , B1.BIRTH_DT
                                                            , NVL(B3.CUST_FS_NM, B1.CUST_FS_NM)                                                           AS CUST_FS_NM
                                                            , NVL(B3.CUST_LS_NM, B1.CUST_LS_NM)                                                           AS CUST_LS_NM
                                                            , NVL(B3.OSA_ADR, B1.OSA_ADR)                                                                 AS OSA_ADR
                                                            , NVL(B3.OSA_ADR_CNTRY_CD, B1.OSA_ADR_CNTRY_CD)                                               AS OSA_ADR_CNTRY_CD
                                                            , B1.RPT_OBJ_DSCD                                                              
                                                            , NVL(B3.TIN_NO, B1.TIN_NO)                                                                   AS TIN_NO
                                                            , NVL(B3.RPT_XCN_YN, B1.RPT_XCN_YN)                                                           AS RPT_XCN_YN
                                                            , NVL(B3.RMK, B1.RMK)                                                                         AS RMK
                                                            , NVL(B3.DDLG_BRCH_CD, B1.DDLG_BRCH_CD)                                                       AS DDLG_BRCH_CD
                                                            , NVL(B3.DDLG_MG_EMP, B1.DDLG_MG_EMP)                                                         AS DDLG_MG_EMP                            
                                                            , B1.FST_ID                                                                  
                                                            , B1.FST_DT                                                                  
                                                            , B1.LT_ID                                                                  
                                                            , B1.LT_DT                                                                  
                                                       FROM (SELECT A1.RPT_YM                                                              
                                                                  , A1.CUST_NO                                                              
                                                                  , A1.CNTRY_CD                                                              
                                                                  , DECODE(A1.CNTRY_CD, 'KR', 'US', A1.CNTRY_CD)                                          AS TRTY_CNTRY_CD
                                                                  , NULL                                                                                  AS ACP_DT
                                                                  , A1.NW_PRX_YN                                                                          
                                                                  , A2.CUST_NM                                                                            
                                                                  , A2.BIRTH_DT                                                                              
                                                                  , NULL                                                                                  AS CUST_FS_NM
                                                                  , NULL                                                                                  AS CUST_LS_NM
                                                                  , FCA_ENCRYPT(FCA_DECRYPT(A2.ENG_ADDR) || FCA_DECRYPT(A2.ENG_DTL_ADDR))                 AS OSA_ADR
                                                                  , A2.ADDR_CNTRY_CD                                                                      AS OSA_ADR_CNTRY_CD
                                                                  , A1.RPT_OBJ_DSCD                                                              
                                                                  , CASE WHEN in_rpt_trty_dscd = '01' THEN '000000000'
                                                                         ELSE NULL
                                                                    END                                                                                   AS TIN_NO
                                                                  , 'N'                                                                                   AS RPT_XCN_YN
                                                                  , NULL                                                                                  AS RMK
                                                                  , A1.DDLG_BRCH_CD 
                                                                  , A1.DDLG_MG_EMP
                                                                  , 'BATCH'                                                                               AS FST_ID
                                                                  , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS FST_DT
                                                                  , 'BATCH'                                                                               AS LT_ID
                                                                  , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS LT_DT
                                                             FROM CRS.TB_GD_M_DDLG A1
                                                                , CRS.TB_GD_M_CUST A2
                                                             WHERE A1.RPT_YM = in_rpt_ym
                                                               AND A1.RPT_OBJ_DSCD = '02'
                                                               AND A1.CUST_NO = A2.CUST_NO
                                                               AND A2.CUST_KND IN ('1', '3')
                                                            ) B1
                                                          , CRS.TB_GD_M_TRTY B2
                                                          , (SELECT A1.RPT_YM
                                                                  , A1.CUST_NO
                                                                  , A1.RPT_TRTY_DSCD
                                                                  , A1.CNTRY_CD
                                                                  , CUST_FS_NM
                                                                  , A1.CUST_LS_NM
                                                                  , A1.OSA_ADR
                                                                  , A1.OSA_ADR_CNTRY_CD
                                                                  , A1.TIN_NO
                                                                  , A1.RPT_XCN_YN
                                                                  , A1.RMK
                                                                  , A1.DDLG_BRCH_CD
                                                                  , A1.DDLG_MG_EMP
                                                             FROM CRS.TB_GD_M_RPT_PRV A1
                                                             WHERE A1.RPT_YM = v_backup_ym
                                                               AND A1.RPT_OBJ_DSCD = '02'
                                                            ) B3
                                                       WHERE B2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                         AND B1.CNTRY_CD = B2.CNTRY_CD
                                                         AND B2.USE_YN = 'Y'
                                                         AND B1.CUST_NO = B3.CUST_NO(+)
                ;
                
                v_btch_cnt := NVL(SQL%ROWCOUNT,0);
                COMMIT;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[보고개인기본 비협조자 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.13';
                v_btch_step_nm := '[보고개인기본 비협조자 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


                /*-------------------------------------------------------------------------------------------------------------
                * [보고법인기본 비협조자 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.14';
	        v_btch_step_nm := '[보고개인기본 비협조자 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                INSERT INTO TB_GD_M_RPT_CRP NOLOGGING ( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CNTRY_CD
                                                      , CUST_NO
                                                      , ACP_DT
                                                      , NW_PRX_YN
                                                      , CUST_NM
                                                      , CUST_ENG_NM
                                                      , CRP_DSCD
                                                      , OSA_ADR
                                                      , OSA_ADR_CNTRY_CD
                                                      , RPT_OBJ_DSCD
                                                      , TIN_NO
                                                      , RPT_XCN_YN
                                                      , RMK
                                                      , DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                     )SELECT B1.RPT_YM
                                                           , B2.RPT_TRTY_DSCD
                                                           , B1.CNTRY_CD
                                                           , B1.CUST_NO
                                                           , B1.ACP_DT
                                                           , B1.NW_PRX_YN
                                                           , NVL(B3.CUST_NM, B1.CUST_NM)                                                                 AS CUST_NM
                                                           , NVL(B3.CUST_ENG_NM, B1.CUST_ENG_NM)                                                         AS CUST_ENG_NM
                                                           , B1.CRP_DSCD                                                                       
                                                           , NVL(B3.OSA_ADR, B1.OSA_ADR)                                                                 AS OSA_ADR
                                                           , NVL(B3.OSA_ADR_CNTRY_CD, B1.OSA_ADR_CNTRY_CD)                                               AS OSA_ADR_CNTRY_CD
                                                           , B1.RPT_OBJ_DSCD                                                                   
                                                           , NVL(B3.TIN_NO, B1.TIN_NO)                                                                   AS TIN_NO
                                                           , NVL(B3.RPT_XCN_YN, B1.RPT_XCN_YN)                                                           AS RPT_XCN_YN
                                                           , NVL(B3.RMK, B3.RMK)                                                                         AS RMK
                                                           , NVL(B3.DDLG_BRCH_CD, B1.DDLG_BRCH_CD)                                                       AS DDLG_BRCH_CD
                                                           , NVL(B3.DDLG_MG_EMP, B1.DDLG_MG_EMP)                                                         AS DDLG_MG_EMP    
                                                           , B1.FST_ID
                                                           , B1.FST_DT
                                                           , B1.LT_ID
                                                           , B1.LT_DT
                                                      FROM (SELECT A1.RPT_YM
                                                                 , A1.CUST_NO
                                                                 , A1.CNTRY_CD
                                                                 , DECODE(A1.CNTRY_CD, 'KR', 'US', A1.CNTRY_CD)                                          AS TRTY_CNTRY_CD
                                                                 , NULL                                                                                  AS ACP_DT
                                                                 , A1.NW_PRX_YN                                                                             
                                                                 , A2.CUST_NM                                                                                        
                                                                 , A2.CUST_ENG_NM                                                                        AS CUST_ENG_NM
                                                                 , 'FATCA101'                                                                            AS CRP_DSCD
                                                                 , FCA_ENCRYPT(FCA_DECRYPT(A2.ENG_ADDR) || FCA_DECRYPT(A2.ENG_DTL_ADDR))                 AS OSA_ADR
                                                                 , A2.ADDR_CNTRY_CD                                                                      AS OSA_ADR_CNTRY_CD
                                                                 , A1.RPT_OBJ_DSCD                                                             
                                                                 , CASE WHEN in_rpt_trty_dscd = '01' THEN '000000000'
                                                                        ELSE NULL
                                                                   END                                                                                   AS TIN_NO
                                                                 , 'N'                                                                                   AS RPT_XCN_YN
                                                                 , NULL                                                                                  AS RMK
                                                                 , A1.DDLG_BRCH_CD
                                                                 , A1.DDLG_MG_EMP
                                                                 , 'BATCH'                                                                               AS FST_ID
                                                                 , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS FST_DT
                                                                 , 'BATCH'                                                                               AS LT_ID
                                                                 , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS LT_DT
                                                            FROM CRS.TB_GD_M_DDLG A1
                                                               , CRS.TB_GD_M_CUST A2
                                                            WHERE A1.RPT_YM = in_rpt_ym
                                                              AND A1.CUST_NO = A2.CUST_NO
                                                              AND A1.RPT_OBJ_DSCD = '02'
                                                              AND A2.CUST_KND IN ('2', '4')
                                                           ) B1
                                                         , CRS.TB_GD_M_TRTY B2
                                                         , (SELECT A1.RPT_YM
                                                                 , A1.CUST_NO
                                                                 , A1.RPT_TRTY_DSCD
                                                                 , A1.CNTRY_CD
                                                                 , A1.CUST_NM
                                                                 , A1.CUST_ENG_NM
                                                                 , A1.CRP_DSCD
                                                                 , A1.OSA_ADR
                                                                 , A1.OSA_ADR_CNTRY_CD
                                                                 , A1.TIN_NO
                                                                 , A1.RPT_XCN_YN 
                                                                 , A1.RMK
                                                                 , A1.DDLG_BRCH_CD
                                                                 , A1.DDLG_MG_EMP
                                                            FROM CRS.TB_GD_M_RPT_CRP A1
                                                            WHERE  A1.RPT_YM = v_backup_ym
                                                            AND A1.RPT_OBJ_DSCD = '02'
                                                           ) B3
                                                      WHERE B1.TRTY_CNTRY_CD = B2.CNTRY_CD
                                                        AND B2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                        AND B2.USE_YN = 'Y'
                                                        AND B1.CUST_NO = B3.CUST_NO(+)
	        
                ;
                
                v_btch_cnt := NVL(SQL%ROWCOUNT,0);
                COMMIT;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[보고법인기본 비협조 배치 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.15';
                v_btch_step_nm := '[보고개인기본 비협조 배치 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                /*-------------------------------------------------------------------------------------------------------------
                * [보고개인기본 보고 대상자 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.16';
	        v_btch_step_nm := '[보고개인기본 보고 대상자 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                INSERT INTO TB_GD_M_RPT_PRV NOLOGGING ( RPT_YM
                                                      , RPT_TRTY_DSCD
                                                      , CNTRY_CD
                                                      , CUST_NO
                                                      , ACP_DT
                                                      , NW_PRX_YN
                                                      , CUST_NM
                                                      , BIRTH_DT
                                                      , CUST_FS_NM
                                                      , CUST_LS_NM
                                                      , OSA_ADR
                                                      , OSA_ADR_CNTRY_CD
                                                      , RPT_OBJ_DSCD
                                                      , TIN_NO
                                                      , RPT_XCN_YN
                                                      , RMK
                                                      , DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                    )SELECT B1.RPT_YM
                                                          , B2.RPT_TRTY_DSCD
                                                          , B1.CNTRY_CD
                                                          , B1.CUST_NO
                                                          , B1.ACP_DT
                                                          , B1.NW_PRX_YN
                                                          , B1.CUST_NM
                                                          , B1.BIRTH_DT
                                                          , NVL(B3.CUST_FS_NM, B1.CUST_FS_NM)                                                           AS CUST_FS_NM
                                                          , NVL(B3.CUST_LS_NM, B1.CUST_LS_NM)                                                           AS CUST_LS_NM
                                                          , NVL(B3.OSA_ADR, B1.OSA_ADR)                                                                 AS OSA_ADR
                                                          , NVL(B3.OSA_ADR_CNTRY_CD, B1.OSA_ADR_CNTRY_CD)                                               AS OSA_ADR_CNTRY_CD
                                                          , B1.RPT_OBJ_DSCD                                                              
                                                          , NVL(B3.TIN_NO, B1.TIN_NO)                                                                   AS TIN_NO
                                                          , NVL(B3.RPT_XCN_YN, B1.RPT_XCN_YN)                                                           AS RPT_XCN_YN
                                                          , NVL(B3.RMK, B1.RMK)                                                                         AS RMK
                                                          , NVL(B3.DDLG_BRCH_CD, B1.DDLG_BRCH_CD)                                                       AS DDLG_BRCH_CD
                                                          , NVL(B3.DDLG_MG_EMP, B1.DDLG_MG_EMP)                                                         AS DDLG_MG_EMP                              
                                                          , B1.FST_ID                                                                  
                                                          , B1.FST_DT                                                                  
                                                          , B1.LT_ID                                                                  
                                                          , B1.LT_DT                                                                  
                                                     FROM (SELECT A1.RPT_YM
                                                                , A1.CUST_NO
                                                                , A2.TAX_CNTRY_CD                                                                       AS CNTRY_CD
                                                                , NULL                                                                                  AS ACP_DT
                                                                , A1.NW_PRX_YN
                                                                , A3.CUST_NM
                                                                , A3.BIRTH_DT
                                                                , A3.CUST_FS_NM
                                                                , A3.CUST_LS_NM
                                                                , FCA_ENCRYPT(FCA_DECRYPT(A3.RES_BASE_ADDR) || FCA_DECRYPT(A3.RES_DTL_ADDR))            AS OSA_ADR
                                                                , A3.RES_CNTRY_CD                                                                       AS OSA_ADR_CNTRY_CD
                                                                , A1.RPT_OBJ_DSCD                            
                                                                , CASE WHEN in_rpt_trty_dscd = '01' AND TRIM(A2.TIN_NO) IS NULL THEN '000000000'
                                                                       ELSE A2.TIN_NO
                                                                  END                                                                                   AS TIN_NO                                
                                                                , 'N'                                                                                   AS RPT_XCN_YN
                                                                , NULL                                                                                  AS RMK
                                                                , A1.DDLG_BRCH_CD
                                                                , A1.DDLG_MG_EMP
                                                                , 'BATCH'                                                                               AS FST_ID
                                                                , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS FST_DT
                                                                , 'BATCH'                                                                               AS LT_ID
                                                                , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS LT_DT
                                                           FROM CRS.TB_GD_M_DDLG A1
                                                              , CRS.TB_MAT_CNTRY_DUE A2
                                                              , CRS.TB_MAT_CUST_DUE A3
                                                           WHERE A1.RPT_YM = in_rpt_ym
                                                           AND A1.CUST_NO = A2.CUST_NO
							   AND A1.CUST_KIND IN ('1', '3')
                                                           AND A2.RL_SEQ = 0
                                                           AND A2.CUST_NO = A3.CUST_NO
                                                           AND A1.RPT_OBJ_DSCD = '01'
                                                          ) B1
                                                        , CRS.TB_GD_M_TRTY B2
                                                        , (SELECT A1.RPT_YM
                                                                , A1.CUST_NO
                                                                , A1.RPT_TRTY_DSCD
                                                                , A1.CNTRY_CD
                                                                , A1.CUST_FS_NM
                                                                , A1.CUST_LS_NM
                                                                , A1.OSA_ADR
                                                                , A1.OSA_ADR_CNTRY_CD
                                                                , A1.TIN_NO
                                                                , A1.RPT_XCN_YN
                                                                , A1.RMK
                                                                , A1.DDLG_BRCH_CD
                                                                , A1.DDLG_MG_EMP
                                                           FROM CRS.TB_GD_M_RPT_PRV A1
                                                           WHERE A1.RPT_YM = v_backup_ym
                                                             AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                             AND A1.RPT_OBJ_DSCD = '01'
                                                          ) B3
                                                     WHERE B1.CNTRY_CD = B2.CNTRY_CD
                                                       AND B2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                       AND B2.USE_YN = 'Y'
                                                       AND B1.CNTRY_CD = B2.CNTRY_CD
                                                       AND B1.CNTRY_CD = B3.CNTRY_CD(+)
                                                       AND B1.CUST_NO = B3.CUST_NO(+)
                ;
                
                v_btch_cnt := NVL(SQL%ROWCOUNT,0);
                COMMIT;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[보고개인기본 보고 대상자 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.17';
                v_btch_step_nm := '[보고개인기본 보고 대상자 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


                /*-------------------------------------------------------------------------------------------------------------
                * [보고개인기본 보고 대상자 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.18';
	        v_btch_step_nm := '[보고개인기본 보고 대상자 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                INSERT INTO TB_GD_M_RPT_CRP NOLOGGING (RPT_YM
                                                      , CUST_NO
                                                      , RPT_TRTY_DSCD
                                                      , CNTRY_CD
                                                      , ACP_DT
                                                      , NW_PRX_YN
                                                      , OSA_ADR
                                                      , OSA_ADR_CNTRY_CD
                                                      , RPT_OBJ_DSCD
                                                      , TIN_NO
                                                      , RPT_XCN_YN
                                                      , RMK
                                                      , DDLG_BRCH_CD
                                                      , DDLG_MG_EMP
                                                      , FST_ID
                                                      , FST_DT
                                                      , LT_ID
                                                      , LT_DT
                                                      , CUST_NM
                                                      , CUST_ENG_NM
                                                      , CRP_DSCD
                                                      )SELECT C1.RPT_YM
                                                            , C1.CUST_NO
                                                            , C1.RPT_TRTY_DSCD
                                                            , C1.CNTRY_CD
                                                            , C1.ACP_DT
                                                            , C1.NW_PRX_YN
                                                            , NVL(C2.OSA_ADR, C1.OSA_ADR)                                                                       AS OSA_ADR
                                                            , NVL(C2.OSA_ADR_CNTRY_CD, C1.OSA_ADR_CNTRY_CD)                                                     AS OSA_ADR_CNTRY_CD
                                                            , C1.RPT_OBJ_DSCD                                             
                                                            , NVL(C2.TIN_NO, C1.TIN_NO)                                                                         AS TIN_NO
                                                            , NVL(C2.RPT_XCN_YN, C1.RPT_XCN_YN)                                                                 AS RPT_XCN_YN
                                                            , NVL(C2.RMK, C1.RMK)                                                                               AS RMK
                                                            , NVL(C2.DDLG_BRCH_CD, C1.DDLG_BRCH_CD)                                                       AS DDLG_BRCH_CD
                                                            , NVL(C2.DDLG_MG_EMP, C1.DDLG_MG_EMP)                                                         AS DDLG_MG_EMP
                                                            , C1.FST_ID                                             
                                                            , C1.FST_DT                                             
                                                            , C1.LT_ID                                                 
                                                            , C1.LT_DT                                                 
                                                            , NVL(C2.CUST_NM, C1.CUST_NM)                                                                       AS CUST_NM
                                                            , NVL(C2.CUST_ENG_NM, C1.CUST_ENG_NM)                                                               AS CUST_ENG_NM
                                                            , NVL(C2.CRP_DSCD, C1.CRP_DSCD)                                                                     AS CRP_DSCD
                                                       FROM (SELECT B1.RPT_YM
                                                                  , NVL(B2.RPT_TRTY_DSCD, '01')                                                                 AS RPT_TRTY_DSCD
                                                                  , B1.CUST_NO                                                   
                                                                  , B1.CNTRY_CD                                                   
                                                                  , NULL                                                                                        AS ACP_DT
                                                                  , B1.NW_PRX_YN
                                                                  , B1.CUST_NM
                                                                  , B1.CUST_ENG_NM
                                                                  , CASE WHEN NVL(B2.RPT_TRTY_DSCD, '01') = '01' THEN
                                                                             CASE WHEN NVL(B3.FATCA_CNT, 0) > 0 AND B1.RL_RLR_YN = 'Y' THEN 'FATCA102'
                                                                                  WHEN     B1.RES_US_YN = 'Y' AND TRIM(B1.RES_FIN_KND) IS NOT NULL
                                                                                       AND (      (   (B1.IRS_RGS_YN = 'Y' AND TRIM(IRS_GIIN_NO) IS NULL) 
                                                                                           OR CRS_UNRPT_YN = 'N'
                                                                                          )
                                                                                               OR B1.IRS_RGS_YN = 'N'
                                                                                               OR B1.IRS_RGS_YN = 'Y'
                                                                                           ) THEN 'FATCA103'
                                                                  
                                                                                  WHEN B1.CRS_UNRPT_YN = 'N' AND B1.RES_US_YN = 'Y' AND B1.CO_FIN_YN = 'N' THEN 'FATCA104'
                                                                                  ELSE 'FATCA101'
                                                                             END
                                                                         ELSE
                                                                             CASE WHEN (B1.PSV_UNFIN_YN = 'Y' OR B1.RL_RLR_YN = 'Y') AND NVL(B4.CRS_CNT, 0) > 0 THEN 'CRS101'
                                                                                  WHEN NVL(B4.CRS_CNT, 0) > 0 AND B1.CO_FIN_YN = 'N' AND B1.RPT_UNSUB_YN = 'Y' THEN 'CRS102'
                                                                                  WHEN NVL(B4.CRS_CNT, 0) > 0 AND B1.CO_FIN_YN = 'N' AND B1.RPT_UNSUB_YN = 'N' THEN 'CRS103'
                                                                                  ELSE 'CRS101'
                                                                         END
                                                                    END                                                                                         AS CRP_DSCD 
                                                                  , B1.OSA_ADR
                                                                  , B1.OSA_CNTRY_CD                                                                            AS OSA_ADR_CNTRY_CD 
                                                                  , B1.RPT_OBJ_DSCD
                                                                  , B1.TIN_NO
                                                                  , 'N'                                                                                         AS RPT_XCN_YN
                                                                  , NULL                                                                                        AS RMK
                                                                  , B1.DDLG_BRCH_CD
                                                                  , B1.DDLG_MG_EMP
                                                                  , 'BATCH'                                                                                     AS FST_ID
                                                                  , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                        AS FST_DT
                                                                  , 'BATCH'                                                                                     AS LT_ID
                                                                  , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                        AS LT_DT 
                                                             FROM (SELECT A1.RPT_YM
                                                                        , A1.CUST_NO
                                                                        , A1.RPT_OBJ_DSCD           
                                                                        , A2.TAX_CNTRY_CD                                                                       AS CNTRY_CD
                                                                        , A2.TIN_NO           
                                                                        , A1.NW_PRX_YN
                                                                        , A3.CUST_NM
                                                                        , A3.CUST_ENG_NM
                                                                        , A3.RL_RLR_YN
                                                                        , A3.RES_US_YN
                                                                        , A3.RES_FIN_KND
                                                                        , A3.IRS_RGS_YN
                                                                        , A3.IRS_GIIN_NO
                                                                        , A3.CRS_UNRPT_YN
                                                                        , A3.RPT_UNSUB_YN
                                                                        , A3.CO_FIN_YN
                                                                        , A3.PSV_UNFIN_YN
                                                                        , A3.CNTRY_CD                                                                           AS OSA_CNTRY_CD
                                                                        , FCA_ENCRYPT(FCA_DECRYPT(A3.BASE_ADDR) || FCA_DECRYPT(A3.DTL_ADDR))                    AS OSA_ADR
                                                                        , A1.DDLG_BRCH_CD
                                                                        , A1.DDLG_MG_EMP
                                                                   FROM CRS.TB_GD_M_DDLG A1
                                                                      , CRS.TB_MAT_CNTRY_DUE A2
                                                                      , CRS.TB_MAT_REPRS_DUE A3
                                                                   WHERE A1.RPT_YM = in_rpt_ym
                                                                   AND A1.CUST_NO = A2.CUST_NO
                                                                   AND A2.RL_SEQ = 0
                                                                   AND A2.CUST_NO = A3.CUST_NO
                                                                   AND A1.RPT_OBJ_DSCD = '01'
								   AND A1.CUST_KIND IN ('2', '4')
                                                                  ) B1
                                                                , CRS.TB_GD_M_TRTY B2
                                                                , (SELECT A1.CUST_NO
                                                                        , COUNT(0) AS FATCA_CNT
                                                                   FROM TB_MAT_CNTRY_DUE A1
                                                                      , TB_GD_M_TRTY A2
                                                                   WHERE A1.TAX_CNTRY_CD = A2.CNTRY_CD
                                                                     AND A1.RL_SEQ > 0
                                                                     AND A2.USE_YN = 'Y'
                                                                     AND A2.RPT_TRTY_DSCD = '01'
                                                                   GROUP BY A1.CUST_NO, A1.RPT_YM       
                                                                  ) B3
                                                                , (SELECT A1.CUST_NO
                                                                        , COUNT(0) AS CRS_CNT
                                                                   FROM TB_MAT_CNTRY_DUE A1
                                                                      , TB_GD_M_TRTY A2
                                                                   WHERE A1.TAX_CNTRY_CD = A2.CNTRY_CD
                                                                     AND A1.RL_SEQ > 0
                                                                     AND A2.USE_YN = 'Y'
                                                                     AND A2.RPT_TRTY_DSCD != '01'
                                                                   GROUP BY A1.CUST_NO, A1.RPT_YM       
                                                                  ) B4
                                                             WHERE B1.CNTRY_CD = B2.CNTRY_CD(+)
                                                               AND B1.CUST_NO = B3.CUST_NO(+)
                                                               AND B1.CUST_NO = B4.CUST_NO(+)
                                                               AND NVL(B2.RPT_TRTY_DSCD, '01') = in_rpt_trty_dscd
                                                               AND (   B2.USE_YN = 'Y'
                                                                    OR NVL(B3.FATCA_CNT, 0) > 0
                                                                    OR NVL(B4.CRS_CNT, 0) > 0
                                                                   )                                        
                                                            ) C1
                                                          , (SELECT A1.CUST_NO
                                                                  , A1.RPT_TRTY_DSCD
                                                                  , A1.CNTRY_CD
                                                                  , A1.OSA_ADR
                                                                  , A1.OSA_ADR_CNTRY_CD
                                                                  , A1.TIN_NO
                                                                  , A1.RPT_XCN_YN
                                                                  , A1.RMK
                                                                  , A1.DDLG_BRCH_CD
                                                                  , A1.DDLG_MG_EMP
                                                                  , A1.CUST_NM
                                                                  , A1.CUST_ENG_NM
                                                                  , A1.CRP_DSCD
                                                             FROM CRS.TB_GD_M_RPT_CRP A1
                                                             WHERE A1.RPT_YM = v_backup_ym
                                                               AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd      
                                                            )C2
                                                       WHERE C1.CNTRY_CD = C2.CNTRY_CD(+)
                                                         AND C1.CUST_NO = C2.CUST_NO(+)
                ;
                
                v_btch_cnt := NVL(SQL%ROWCOUNT,0);
                COMMIT;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[보고개인기본 보고 대상자 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.19';
                v_btch_step_nm := '[보고개인기본 보고 대상자 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                /*-------------------------------------------------------------------------------------------------------------
                * [보고계좌기본 생성 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.20';
	        v_btch_step_nm := '[보고계좌기본 생성 시작]';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                v_btch_cnt := 0;
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
	        
                FOR v_rpt_acno IN cur_rpt_acno LOOP
                    INSERT INTO TB_GD_M_RPT_ACNO NOLOGGING( RPT_YM
                                                          , RPT_TRTY_DSCD
                                                          , CNTRY_CD
                                                          , CUST_NO
                                                          , ACC_NO
                                                          , LGRTP_CD
                                                          , MIDTP_CD
                                                          , SMTP_CD
                                                          , DETL_TP_CD
                                                          , PRD_DSCD
                                                          , CRCD
                                                          , ACT_EVL_FRCR_RMND
                                                          , INT_ERN_FRCR_AMT
                                                          , DVD_ERN_FRCR_AMT
                                                          , ETC_ERN_FRCR_AMT
                                                          , ASST_SLN_RDP_FRCR_AMT
                                                          , RPT_YN
                                                          , ACC_STAT
                                                          , FST_ID
                                                          , FST_DT
                                                          , LT_ID
                                                          , LT_DT
                                                          ) VALUES (  v_rpt_acno.RPT_YM
                                                                    , v_rpt_acno.RPT_TRTY_DSCD
                                                                    , v_rpt_acno.CNTRY_CD
                                                                    , v_rpt_acno.CUST_NO
                                                                    , v_rpt_acno.ACC_NO
                                                                    , v_rpt_acno.LGRTP_CD
                                                                    , v_rpt_acno.MIDTP_CD
                                                                    , v_rpt_acno.SMTP_CD
                                                                    , v_rpt_acno.DETL_TP_CD
                                                                    , v_rpt_acno.PRD_DSCD
                                                                    , v_rpt_acno.CRCD
                                                                    , v_rpt_acno.ACT_EVL_FRCR_RMND
                                                                    , v_rpt_acno.INT_ERN_FRCR_AMT
                                                                    , v_rpt_acno.DVD_ERN_FRCR_AMT
                                                                    , v_rpt_acno.ETC_ERN_FRCR_AMT
                                                                    , v_rpt_acno.ASST_SLN_RDP_FRCR_AMT
                                                                    , v_rpt_acno.RPT_YN
                                                                    , v_rpt_acno.ACC_STAT
                                                                    , v_rpt_acno.FST_ID
                                                                    , v_rpt_acno.FST_DT
                                                                    , v_rpt_acno.LT_ID
                                                                    , v_rpt_acno.LT_DT      
                                                                   )     
                    ;

                    v_btch_cnt  := v_btch_cnt + NVL(SQL%ROWCOUNT,0);
                    COMMIT;
                    
                END LOOP;
	        
                /*-------------------------------------------------------------------------------------------------------------
                *[보고계좌기본 생성 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.21';
                v_btch_step_nm := '[보고계좌기본 생성 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                /*-------------------------------------------------------------------------------------------------------------
                *[백업 보고개인기본 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.22';
                v_btch_step_nm := '[백업 보고개인기본 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
                
                DELETE FROM TB_GD_M_RPT_PRV
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                COMMIT;

                 /*-------------------------------------------------------------------------------------------------------------
                *[백업 보고개인기본 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.23';
                v_btch_step_nm := '[백업 보고개인기본 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

                /*-------------------------------------------------------------------------------------------------------------
                *[백업 보고법인기본 시작]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.24';
                v_btch_step_nm := '[백업 보고법인기본 시작]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
                
                DELETE FROM TB_GD_M_RPT_CRP
                WHERE RPT_YM = v_backup_ym
                  AND RPT_TRTY_DSCD = in_rpt_trty_dscd;
                
                COMMIT;

                 /*-------------------------------------------------------------------------------------------------------------
                *[백업 보고법인기본 종료]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.25';
                v_btch_step_nm := '[백업 보고법인기본 종료]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            END IF;

	    /*-------------------------------------------------------------------------------------------------------------
            *[보고대상/계좌기본 생성 배치 완료]
            *-------------------------------------------------------------------------------------------------------------*/
            v_btch_prgm_step := '9_END';
	    v_btch_step_nm := '[보고대상/계좌기본 생성 배치 완료]';
	    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            v_btch_cnt := 0;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);


        EXCEPTION 
            WHEN define_user_error THEN        

                ROLLBACK;
                out_msg_cd := v_stts_cod;
                out_msg := v_rmks;
                v_btch_prgm_step := '9_END';
	        v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
		
                
            WHEN OTHERS THEN
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
		v_btch_prgm_step := '9_END';
                v_rmks     := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
		
		ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
    END;

    FUNCTION SELECT_DUE_RPT_YN( in_cust_no        IN NUMBER
                              , in_cust_kind      IN VARCHAR2
                              ) RETURN VARCHAR2 IS
    
        /******************************************************************************
        NAME     : SELECT_DUE_RPT_YN
        PURPOSE  : 본인확인서 보고대상 여부 확인
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2016-07-19                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/
        v_rpt_yn                                                     VARCHAR2(1)                         DEFAULT  'N'       ;
        
        BEGIN
      
            IF in_cust_kind IN ('1', '3') THEN
                SELECT DECODE(COUNT(0), 0, 'N', 'Y')
                     INTO
                       v_rpt_yn
                FROM TB_MAT_CNTRY_DUE A1
                     INNER JOIN TB_GD_M_TRTY A2
                      ON A1.TAX_CNTRY_CD = A2.CNTRY_CD 
                WHERE A1.CUST_NO = in_cust_no
                  AND A1.RL_SEQ = 0
                  AND A2.USE_YN = 'Y'
                  AND ROWNUM = 1;
            ELSE
                SELECT CASE WHEN B2.TAX_CNTRY_CNT > 0 THEN 'Y'
                            WHEN B1.RPT_UNSUB_YN = 'N' THEN 'Y'
                            WHEN B1.IRS_RGS_YN = 'N' THEN 'Y'
                            WHEN B3.RL_TAX_CNTRY_CNT > 0 AND B1.PSV_UNFIN_YN = 'Y' THEN 'Y'            
                            ELSE 'N'
                       END
                    INTO
                       v_rpt_yn    
                FROM TB_MAT_REPRS_DUE B1
                     LEFT OUTER JOIN (SELECT A1.CUST_NO
                                           , COUNT(0) AS TAX_CNTRY_CNT
                                      FROM TB_MAT_CNTRY_DUE A1
                                           INNER JOIN  TB_GD_M_TRTY A2
                                            ON A1.TAX_CNTRY_CD = A2.CNTRY_CD
                                      WHERE A1.CUST_NO = in_cust_no
                                        AND A1.RL_SEQ = 0
                                        AND A2.USE_YN = 'Y' 
                                      GROUP BY A1.CUST_NO        
                                     ) B2
                      ON B1.CUST_NO = B2.CUST_NO
                     LEFT OUTER JOIN (SELECT A1.CUST_NO
                                           , COUNT(0) AS RL_TAX_CNTRY_CNT
                                      FROM TB_MAT_CNTRY_DUE A1
                                           INNER JOIN  TB_GD_M_TRTY A2
                                            ON A1.TAX_CNTRY_CD = A2.CNTRY_CD
                                      WHERE A1.CUST_NO = in_cust_no
                                        AND A1.RL_SEQ > 0
                                        AND A2.USE_YN = 'Y' 
                                      GROUP BY A1.CUST_NO        
                                     ) B3
                      ON B1.CUST_NO = B3.CUST_NO
                WHERE B1.CUST_NO = in_cust_no;
            
            END IF;
            
            RETURN v_rpt_yn;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_rpt_yn := 'N';
        RETURN v_rpt_yn;
    END;


    PROCEDURE TRUNCATE_TABLE ( tname VARCHAR2) 
    AS 
        /******************************************************************************
        NAME     : TRUNCATE_TABLE
        PURPOSE  : 테이블 truncate
        REVISIONS:
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2017-12-12                   1. Created this procedure.
        
        NOTES:
        ******************************************************************************/    
        CRSOR INTEGER; 
        
        RVAL INTEGER;
        
        BEGIN 
            CRSOR := DBMS_SQL.OPEN_CURSOR; 
            DBMS_SQL.PARSE(CRSOR, 'TRUNCATE TABLE '|| TNAME ,DBMS_SQL.V7); 
            RVAL := DBMS_SQL.EXECUTE(CRSOR); 
            DBMS_SQL.CLOSE_CURSOR(CRSOR); 
    END;

END;
/