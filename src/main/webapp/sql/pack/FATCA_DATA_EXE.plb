CREATE OR REPLACE PACKAGE BODY CRS.FATCA_DATA_EXE AS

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
        FROM TB_SYS_BTCH_LOG A1
        WHERE A1.RPT_YM = in_rpt_ym
          AND A1.RPT_TRTY_DSCD = in_rpt_trty_dscd          
          AND A1.BTCH_PRGM_ID = in_btch_prgm_id
          AND SNO = in_sno
        ;
        

           
        INSERT INTO TB_SYS_BTCH_LOG NOLOGGING (  RPT_YM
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

    PROCEDURE ACT_DATA_EXE(  in_rpt_ym         IN VARCHAR2
                          , in_rpt_trty_dscd  IN VARCHAR2
                          , out_msg_cd        OUT VARCHAR2
                          , out_msg           OUT VARCHAR2              
                          )
    IS
        /******************************************************************************
        NAME:       ACT_DATA_EXE
        PURPOSE:    계좌원장데이터 마이그레이션
        REVISIONS:0
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2019-02-13                   1. Created this procedure.
        
        NOTES:
        1) 배치작업용 메인 프로그램.
        2) 파라메터
        in_rpt_ym(보고기준일자): '201806'
        ******************************************************************************/

        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
            v_btch_prgm_id := 'ACT_DATA_EXE';
            v_btch_prgm_nm:= '계좌원장데이터 마이그레이션';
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
            FROM TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /**
            *FATCA상품기본 삭제
            */
            DELETE FROM TB_GD_MAT_PRD
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            COMMIT;

            /**
            *FATCA고객별계좌원장 삭제
            */	    
            DELETE FROM TB_GD_M_ACT
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            COMMIT;

            /**
            *FATCA계좌기본 삭제
            */
            DELETE FROM TB_GD_D_ACT
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
            
            COMMIT;
            
            v_btch_prgm_step := '1.00';
            v_btch_step_nm := '[년도별 데이터 삭제]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
                                                
            /***
            * 상품분류 생성
            */
            INSERT INTO TB_GD_MAT_PRD( RPT_YM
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
                                           , 'batch'                                               AS    PROCS_EMPNO
                                           , TO_CHAR(SYSDATE, 'YYYYMMDD')                          AS    PROCS_DT
                                           , TO_CHAR(SYSDATE, 'HH24MISS')                          AS    PROCS_TM
                                           , 'batch'                                               AS    LST_ID
                                           , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                  AS    LST_DT
                                      FROM TB_MAT_GDS                                 
                                      UNION ALL                                     
                                      SELECT in_rpt_ym                                               AS RPT_YM
                                           , '01'                                                    AS RPT_TRTY_DSCD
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
                                           , 'batch'                                                 AS    PROCS_EMPNO
                                           , TO_CHAR(SYSDATE, 'YYYYMMDD')                            AS    PROCS_DT
                                           , TO_CHAR(SYSDATE, 'HH24MISS')                            AS    PROCS_TM
                                           , 'batch'                                                 AS    LST_ID
                                           , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                    AS    LST_DT
                                      FROM TB_MAT_CTS;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            v_btch_prgm_step := '1.01';
            v_btch_step_nm := '[상품분류 생성]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
        
            IF in_rpt_trty_dscd = '01'THEN
                /**
                * FATCA고객별계좌원장
                */
                INSERT INTO TB_GD_M_ACT( RPT_YM
                                       , RPT_TRTY_DSCD
                                       , CUST_NO
                                       , ACC_NO
                                       , OPN_DT
                                       , CNCL_DT
                                       , PROCS_EMPNO
                                       , PROCS_DT
                                       , PROCS_TM
                                       )(SELECT A1.RPT_YM
                                              , '01'                        AS RPT_TRTY_DSCD
                                              , A1.CUST_NO
                                              , A1.ACC_NO
                                              , A1.OPN_DT
                                              , A1.CNCL_DT
                                              , A1.PROCS_EMPNO
                                              , A1.PROCS_DT
                                              , A1.PROCS_TM
                                         FROM TB_MAT_ACC A1
                                         WHERE A1.RPT_YM = in_rpt_ym
                                        )
                ;
                
                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
            
                /*-------------------------------------------------------------------------------------------------------------
                *[고객별계좌원장 생성]
                *-------------------------------------------------------------------------------------------------------------*/
                v_btch_prgm_step := '1.02';
                v_btch_step_nm := '[고객별계좌원장 생성]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
            
                INSERT INTO TB_GD_D_ACT(  RPT_YM
                                        , RPT_TRTY_DSCD
                                        , CUST_NO
                                        , ACC_NO
                                        , DETL_TP_CD
                                        , LGRTP_CD
                                        , MIDTP_CD
                                        , SMTP_CD
                                        , PRD_DSCD
                                        , OPN_DT
                                        , CNCL_DT
                                        , REG_BRCH_CD
                                        , ACC_STAT
                                        , MG_BRCH_CD
                                        , ACC_OPDT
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
                                       )(SELECT A1.RPT_YM
                                              , '01'                                   AS RPT_TRTY_DSCD
                                              , A1.CUST_NO                      
                                              , A1.ACC_NO                      
                                              , A1.DETL_TP_CD                      
                                              , A1.LRGTP_CD                      
                                              , A1.MIDTP_CD                      
                                              , A1.SMTP_CD                      
                                              , 'CTS'                                  AS PRD_DSCD
                                              , A2.OPN_DT                      
                                              , A2.CNCL_DT                      
                                              , A3.REG_BRCH_CD                      
                                              , A3.ACC_STAT    
                                              , A3.MG_BRCH_CD
                                              , A3.ACC_OPDT
                                              , A1.TOTAL_BAL                           AS ACT_EVL_FRCR_RMND
                                              , A1.TOTAL_PAY                           AS INT_ERN_FRCR_AMT 
                                              , 0                                      AS DVD_ERN_FRCR_AMT
                                              , 0                                      AS ETC_ERN_FRCR_AMT
                                              , 0                                      AS ASST_SLN_RDP_AMT
                                              , 'USD'                                  AS CRCD     
                                              , TRUNC(A1.TOTAL_BAL / EXCHANGE_RATE, 2) AS ACT_EVL_FRCR_RMND
                                              , TRUNC(A1.TOTAL_PAY / EXCHANGE_RATE, 2) AS INT_ERN_FRCR_AMT
                                              , 0                                      AS DVD_ERN_FRCR_AMT
                                              , 0                                      AS ETC_ERN_FRCR_AMT
                                              , 0                                      AS ASST_SLN_RDP_FRCR_AMT
                                              , A1.RPT_YM || '31'                      AS RMND_BS_DT                 
                                              , A1.PROCS_EMPNO                         AS FST_ID
                                              , A1.PROCS_DT||A1.PROCS_TM               AS FST_DT
                                              , A1.PROCS_EMPNO                         AS LT_ID
                                              , A1.PROCS_DT||A1.PROCS_TM               AS LT_DT
                                         FROM TB_MAT_ACC_CTS A1
                                            , TB_GD_M_ACT A2
                                            , TB_MAT_CUST_INFO A3
                                            , TB_COAC_DUE_STD A4
                                         WHERE A1.RPT_YM = A2.RPT_YM
                                           AND A1.CUST_NO = A2.CUST_NO
                                           AND A1.ACC_NO = A2.ACC_NO
                                           AND A2.CUST_NO = A3.CUST_NO
                                           AND A2.ACC_NO = A3.ACC_NO
                                           AND A1.RPT_YM = A4.RPT_YM
                                           AND A4.CNTRY_CD = 'US'
                                           AND A1.RPT_YM = in_rpt_ym
                                         UNION ALL
                                         SELECT A1.RPT_YM
                                              , '01'                                   AS RPT_TRTY_DSCD
                                              , A1.CUST_NO                      
                                              , A1.ACC_NO                      
                                              , A1.DETL_TP_CD                      
                                              , A1.LRGTP_CD                      
                                              , A1.MIDTP_CD                      
                                              , A1.SMTP_CD                      
                                              , 'GDS'                                  AS PRD_DSCD
                                              , A2.OPN_DT                      
                                              , A2.CNCL_DT                      
                                              , A3.REG_BRCH_CD                      
                                              , A3.ACC_STAT    
                                              , A3.MG_BRCH_CD
                                              , A3.ACC_OPDT
                                              , A1.TOTAL_BAL                           AS ACT_EVL_FRCR_RMND
                                              , A1.TOTAL_PAY                           AS INT_ERN_FRCR_AMT 
                                              , 0                                      AS DVD_ERN_FRCR_AMT
                                              , 0                                      AS ETC_ERN_FRCR_AMT
                                              , 0                                      AS ASST_SLN_RDP_AMT
                                              , 'USD'                                  AS CRCD     
                                              , TRUNC(A1.TOTAL_BAL / EXCHANGE_RATE, 2) AS ACT_EVL_FRCR_RMND
                                              , TRUNC(A1.TOTAL_PAY / EXCHANGE_RATE, 2) AS INT_ERN_FRCR_AMT
                                              , 0                                      AS DVD_ERN_FRCR_AMT
                                              , 0                                      AS ETC_ERN_FRCR_AMT
                                              , 0                                      AS ASST_SLN_RDP_FRCR_AMT
                                              , A1.RPT_YM || '31'                      AS RMND_BS_DT                 
                                              , A1.PROCS_EMPNO                         AS FST_ID
                                              , A1.PROCS_DT||A1.PROCS_TM               AS FST_DT
                                              , A1.PROCS_EMPNO                         AS LT_ID
                                              , A1.PROCS_DT||A1.PROCS_TM               AS LT_DT
                                         FROM TB_MAT_ACC_GDS A1
                                            , TB_GD_M_ACT A2
                                            , TB_MAT_CUST_INFO A3
                                            , TB_COAC_DUE_STD A4
                                         WHERE A1.RPT_YM = A2.RPT_YM
                                           AND A1.CUST_NO = A2.CUST_NO
                                           AND A1.ACC_NO = A2.ACC_NO
                                           AND A2.CUST_NO = A3.CUST_NO
                                           AND A2.ACC_NO = A3.ACC_NO
                                           AND A1.RPT_YM = A4.RPT_YM
                                           AND A4.CNTRY_CD = 'US'
                                           AND A1.RPT_YM = in_rpt_ym
                                        )
                ;

                v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                COMMIT;
            
                v_btch_prgm_step := '1.03';
                v_btch_step_nm := '[FATCA계좌기본 생성]';
                v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);            

                IF in_rpt_ym = '201412' AND in_rpt_trty_dscd = '01' THEN

                    DELETE FROM TB_GD_M_ACT
                    WHERE RPT_YM = '201406'
                    AND RPT_TRTY_DSCD = in_rpt_trty_dscd;      
            
                    COMMIT;
            
                    DELETE FROM TB_GD_D_ACT
                    WHERE RPT_YM = '201406'
                    AND RPT_TRTY_DSCD = in_rpt_trty_dscd;   
                    
                    
                                   
                    COMMIT;
                
                    /**
                    * 2014년 12월 기준의 경우 2014년 06월 잔액기준 데이터 필요함.
                    * FATCA고객별계좌원장
                    */
                    INSERT INTO TB_GD_M_ACT( RPT_YM
                                           , RPT_TRTY_DSCD
                                           , CUST_NO
                                           , ACC_NO
                                           , OPN_DT
                                           , CNCL_DT
                                           , PROCS_EMPNO
                                           , PROCS_DT
                                           , PROCS_TM
                                           )(SELECT A1.RPT_YM
                                                  , '01'                        AS RPT_TRTY_DSCD
                                                  , A1.CUST_NO
                                                  , A1.ACC_NO
                                                  , A1.OPN_DT
                                                  , A1.CNCL_DT
                                                  , A1.PROCS_EMPNO
                                                  , A1.PROCS_DT
                                                  , A1.PROCS_TM
                                             FROM TB_MAT_ACC A1
                                             WHERE A1.RPT_YM = '201406'
                                            )
                    ;
                 
                    v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                    COMMIT;
                
                    v_btch_prgm_step := '1.04';
                    v_btch_step_nm := '[2014년 06월 FATCA고객별계좌 생성]';
                    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                    CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
                 
                    INSERT INTO TB_GD_D_ACT(  RPT_YM
                                            , RPT_TRTY_DSCD
                                            , CUST_NO
                                            , ACC_NO
                                            , DETL_TP_CD
                                            , LGRTP_CD
                                            , MIDTP_CD
                                            , SMTP_CD
                                            , PRD_DSCD
                                            , OPN_DT
                                            , CNCL_DT
                                            , REG_BRCH_CD
                                            , ACC_STAT
                                            , MG_BRCH_CD
                                            , ACC_OPDT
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
                                           )(SELECT A1.RPT_YM
                                                  , '01'                                   AS RPT_TRTY_DSCD
                                                  , A1.CUST_NO                      
                                                  , A1.ACC_NO                      
                                                  , A1.DETL_TP_CD                      
                                                  , A1.LRGTP_CD                      
                                                  , A1.MIDTP_CD                      
                                                  , A1.SMTP_CD                      
                                                  , 'CTS'                                  AS PRD_DSCD
                                                  , A2.OPN_DT                      
                                                  , A2.CNCL_DT                      
                                                  , A3.REG_BRCH_CD                      
                                                  , A3.ACC_STAT    
                                                  , A3.MG_BRCH_CD
                                                  , A3.ACC_OPDT
                                                  , A1.TOTAL_BAL                           AS ACT_EVL_FRCR_RMND
                                                  , A1.TOTAL_PAY                           AS INT_ERN_FRCR_AMT 
                                                  , 0                                      AS DVD_ERN_FRCR_AMT
                                                  , 0                                      AS ETC_ERN_FRCR_AMT
                                                  , 0                                      AS ASST_SLN_RDP_AMT
                                                  , 'USD'                                  AS CRCD     
                                                  , TRUNC(A1.TOTAL_BAL / 1014.40, 2)      AS ACT_EVL_FRCR_RMND
                                                  , TRUNC(A1.TOTAL_PAY / 1014.40, 2)      AS INT_ERN_FRCR_AMT
                                                  , 0                                      AS DVD_ERN_FRCR_AMT
                                                  , 0                                      AS ETC_ERN_FRCR_AMT
                                                  , 0                                      AS ASST_SLN_RDP_FRCR_AMT
                                                  , '20140630'                             AS RMND_BS_DT                 
                                                  , A1.PROCS_EMPNO                         AS FST_ID
                                                  , A1.PROCS_DT||A1.PROCS_TM               AS FST_DT
                                                  , A1.PROCS_EMPNO                         AS LT_ID
                                                  , A1.PROCS_DT||A1.PROCS_TM               AS LT_DT
                                             FROM TB_MAT_ACC_CTS A1
                                                , TB_GD_M_ACT A2
                                                , TB_MAT_CUST_INFO A3
                                             WHERE A1.RPT_YM = A2.RPT_YM
                                               AND A1.CUST_NO = A2.CUST_NO
                                               AND A1.ACC_NO = A2.ACC_NO
                                               AND A2.CUST_NO = A3.CUST_NO
                                               AND A2.ACC_NO = A3.ACC_NO
                                               AND A1.RPT_YM = '201406'
                                             UNION ALL
                                             SELECT A1.RPT_YM
                                                  , '01'                                   AS RPT_TRTY_DSCD
                                                  , A1.CUST_NO                      
                                                  , A1.ACC_NO                      
                                                  , A1.DETL_TP_CD                      
                                                  , A1.LRGTP_CD                      
                                                  , A1.MIDTP_CD                      
                                                  , A1.SMTP_CD                      
                                                  , 'GDS'                                  AS PRD_DSCD
                                                  , A2.OPN_DT                      
                                                  , A2.CNCL_DT                      
                                                  , A3.REG_BRCH_CD                      
                                                  , A3.ACC_STAT    
                                                  , A3.MG_BRCH_CD
                                                  , A3.ACC_OPDT
                                                  , A1.TOTAL_BAL                           AS ACT_EVL_FRCR_RMND
                                                  , A1.TOTAL_PAY                           AS INT_ERN_FRCR_AMT 
                                                  , 0                                      AS DVD_ERN_FRCR_AMT
                                                  , 0                                      AS ETC_ERN_FRCR_AMT
                                                  , 0                                      AS ASST_SLN_RDP_AMT
                                                  , 'USD'                                  AS CRCD     
                                                  , TRUNC(A1.TOTAL_BAL / 1014.40, 2)      AS ACT_EVL_FRCR_RMND
                                                  , TRUNC(A1.TOTAL_PAY / 1014.40, 2)      AS INT_ERN_FRCR_AMT
                                                  , 0                                      AS DVD_ERN_FRCR_AMT
                                                  , 0                                      AS ETC_ERN_FRCR_AMT
                                                  , 0                                      AS ASST_SLN_RDP_FRCR_AMT
                                                  , '20140630'                             AS RMND_BS_DT                  
                                                  , A1.PROCS_EMPNO                         AS FST_ID
                                                  , A1.PROCS_DT||A1.PROCS_TM               AS FST_DT
                                                  , A1.PROCS_EMPNO                         AS LT_ID
                                                  , A1.PROCS_DT||A1.PROCS_TM               AS LT_DT
                                             FROM TB_MAT_ACC_GDS A1
                                                , TB_GD_M_ACT A2
                                                , TB_MAT_CUST_INFO A3
                                             WHERE A1.RPT_YM = A2.RPT_YM
                                               AND A1.CUST_NO = A2.CUST_NO
                                               AND A1.ACC_NO = A2.ACC_NO
                                               AND A2.CUST_NO = A3.CUST_NO
                                               AND A2.ACC_NO = A3.ACC_NO
                                               AND A1.RPT_YM = '201406'
                                            )
                    ;

                    v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
                    COMMIT;
            
                    v_btch_prgm_step := '1.06';
                    v_btch_step_nm := '[2014년 06월 FATCA계좌기본 생성]';
                    v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
                    CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);  
        
                END IF;
            
            END IF;

        EXCEPTION
            WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
                ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);   
    END;


    PROCEDURE DDLG_DATA_EXE(  in_rpt_ym         IN VARCHAR2
                           , in_rpt_trty_dscd  IN VARCHAR2
                           , out_msg_cd        OUT VARCHAR2
                           , out_msg           OUT VARCHAR2               
                           )
    IS
        /******************************************************************************
        NAME:       DDLG_DATA_EXE
        PURPOSE:    실사대상자 마이그레이션
        REVISIONS:0
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2019-02-13                   1. Created this procedure.
        
        NOTES:
        1) 배치작업용 메인 프로그램.
        2) 파라메터
        in_rpt_ym(보고기준일자): '201806'
        ******************************************************************************/

        BEGIN

            /*-----------------------------------------------------------------------------------------------------------
            *변수 셋팅
            *-------------------------------------------------------------------------------------------------------------*/
            v_stts_cod := '00';
            out_msg_cd := v_stts_cod;
            v_btch_prgm_id := 'DDLG_DATA_EXE';
            v_btch_prgm_nm:= '실사대상자 마이그레이션';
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
            FROM TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /**
            *예외법인 삭제
            */
            DELETE FROM TB_GD_M_XCP_CRP
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;

            /**
            *실사대상자 삭제
            */
            DELETE FROM TB_GD_M_DDLG
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
                        
            COMMIT;
            
            v_btch_prgm_step := '1.00';
            v_btch_step_nm := '[년도별 데이터 삭제]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);                                        
        
            /**
            * 예외법인 관리
            */
            INSERT INTO TB_GD_M_XCP_CRP( RPT_YM
                                        , CUST_NO
                                        , RPT_TRTY_DSCD
                                        , CNTRY_CD
                                        , CUST_NM
                                        , FIN_YN
                                        , GOV_YN
                                        , LST_YN
                                        , NEW_YN
                                        , RPT_YN
                                        , RPT_REASON
                                        , PRC_BRCH_CD
                                        , DFN_YN
                                        , DDLG_BRCH_CD
                                        , PROCS_EMPNO
                                        , PROCS_DT
                                        , PROCS_TM
                                        , LST_ID
                                        , LST_DT
                                       )
                                       SELECT in_rpt_ym                             AS RPT_YM
                                            , A1.CUST_NO
                                            , DECODE(A1.CNTRY_CD, 'US', '01', '02') AS RPT_TRTY_DSCD
                                            , A1.CNTRY_CD
                                            , A1.CUST_NM
                                            , A1.FIN_YN
                                            , A1.GOV_YN
                                            , A1.LST_YN
                                            , A1.NEW_YN
                                            , A1.RPT_YN
                                            , A1.RPT_REASON
                                            , A1.PRC_BRCH_CD
                                            , 'Y'                                   AS DFN_YN
                                            , A1.PRC_BRCH_CD
                                            , A1.PROCS_EMPNO
                                            , A1.PROCS_DT
                                            , A1.PROCS_TM
                                            , A1.LST_ID
                                            , A1.LST_DT
                                       FROM TB_BATCH_RPT_EXCEPTION A1            
            ;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            v_btch_prgm_step := '2.01';
            v_btch_step_nm := '[예외법인 관리 생성]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
      

            /**
            * 실사대상자 저장
            */
            INSERT INTO TB_GD_M_DDLG( RPT_YM
                                    , RPT_TRTY_DSCD
                                    , CUST_NO
                                    , CNTRY_CD
                                    , DDLG_BRCH_CD
                                    , PRV_DDLG_BRCH_CD
                                    , DDLG_BRCH_CHG_YN
                                    , DDLG_MG_EMP
                                    , PRV_DDLG_MG_EMP
                                    , LST_ACC_NO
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
                                    )SELECT in_rpt_ym                                                         AS RPT_YM               /**보고기준년월*/
                                     , DECODE(B1.CNTRY_CD, 'US', '01', 'KR', '01', '02')                      AS RPT_TRTY_DSCD        /**보고조약구분코드*/
                                     , B1.CUST_NO                                                                                     /**고객번호*/
                                     , B1.CNTRY_CD                                                                                    /**국가코드*/
                                     , B1.PRC_BRCH_CD                                                         AS DDLG_BRCH_CD         /**관리지점*/                                                                           
                                     , NULL                                                                   AS PRV_DDLG_BRCH_CD     /**직전실사지점코드*/                                     
                                     , 'N'                                                                    AS DDLG_BRCH_CHG_YN     /**실사지점변경여부*/                     
                                     , B1.PROC_EMP_NO                                                         AS DDLG_MG_EMP          /**실사담당자*/                                    
                                     , NULL                                                                   AS PRV_DDLG_MG_EMP      /**직전실사담당자**/                                    
                                     , B2.LST_ACC                                                             AS LST_ACC_NO           /**최근개설한 계좌번호*/                     
                                     , B1.CUST_KND                                                            AS CUST_KIND            /**개인법인구분코드*/
                                     , B2.NW_PRX_YN                                                                                   /**신규기존구분코드*/                     
                                     , B1.RPT_YM||'31'                                                        AS RMND_BS_DT           /**잔액기준일자*/                                  
                                     , B4.ACT_EVL_RMND                                                                                /**계좌평가잔액*/                                    
                                     , B4.INT_ERN_AMT                                                                                 /**이자수익금액*/                   
                                     , B4.DVD_ERN_AMT                                                                                 /**배당수익금액*/                                     
                                     , B4.ETC_ERN_AMT                                                                                 /**기타수익금액*/                                    
                                     , B4.ASST_SLN_RDP_AMT                                                                            /**자산매각상환금액*/
                                     , 'USD'                                                                  AS CRCD                 /**통화코드*/ 
                                     , B4.ACT_EVL_FRCR_RMND                                                                           /**계좌평가외화잔액*/                                                                           
                                     , B4.INT_ERN_FRCR_AMT                                                                            /**이자수익외화잔액*/
                                     , B4.DVD_ERN_FRCR_AMT                                                                            /**배당수익외화잔액*/
                                     , B4.ETC_ERN_FRCR_AMT                                                                            /**기타수익외화잔액*/
                                     , B4.ASST_SLN_RDP_FRCR_AMT                                                                       /**자산매각상환외화잔액*/
                                     , SUBSTR(in_rpt_ym, 1, 4) + 1 || '0601'                                  AS CLSN_DT              /**마감일자*/
                                     , NULL                                                                   AS CLSN_PRCS_EMPNO      /**마감처리사원번호*/
                                     , 'Y'                                                                    AS CLSN_YN              /**마감여부*/
                                     , CASE WHEN B5.CUST_NO IS NULL THEN 'Y'                             
                                            ELSE 'N'                                         
                                       END                                                                    AS DDLG_OBJ_YN          /**실사대상여부*/
                                       /**
                                       * 계좌금액구분코드
                                       * 0:없음
                                       * 1:소액
                                       * 2:고액
                                       */                                     
                                     , CASE WHEN B1.CUST_KND IN ('1', '3') THEN                 /**개인*/
                                                CASE WHEN B2.NW_PRX_YN = 'Y' THEN '0'          /**해당없음*/
                                                     ELSE
                                                         CASE WHEN B4.ACT_EVL_FRCR_RMND >= 1000000 THEN '2'
                                                              WHEN B4.ACT_EVL_FRCR_RMND < 1000000 AND B1.CNTRY_CD NOT IN ('US', 'KR') THEN '1'
                                                              WHEN (B4.ACT_EVL_FRCR_RMND >= 50000 AND B4.ACT_EVL_FRCR_RMND < 1000000) AND B1.CNTRY_CD IN ('US', 'KR') THEN '1'
                                                         END 
                                                END
                                            ELSE '03'      
                                       END                                                                    AS ACT_AMT_DSCD
                                       /**
                                       * 전산확인 구분코드
                                       * 0:없음
                                       * 1:USI미발견
                                       * 2:USI발견
                                       */                                     
                                     , CASE WHEN B1.CUST_KND IN ('1', '3') THEN '2'
                                            ELSE '0'
                                       END                                                                    AS CBC_CNFM_DSCD
                                       /**
                                       * 문서확인 구분코드
                                       * 0:확인불필요
                                       * 1:확인필요
                                       */                                     
                                     , CASE WHEN     B1.CUST_KND IN ('1', '3') 
                                                 AND B2.NW_PRX_YN = 'N'
                                                 AND B4.ACT_EVL_FRCR_RMND >= 1000000 THEN '1'  
                                            ELSE '0'    
                                       END                                                                    AS DCM_CNFM_DSCD
                                       /**
                                       * 고객관련의견 구분코드
                                       * 0:확인불필요
                                       * 1:확인필요
                                       */                                     
                                     , CASE WHEN     B1.CUST_KND IN ('1', '3') 
                                                 AND B2.NW_PRX_YN = 'N'
                                                 AND B4.ACT_EVL_FRCR_RMND >= 1000000 THEN '1'  
                                            ELSE '0'    
                                       END                                                                    AS CUST_RTL_OPNN_DSCD
                                       /**
                                       * 확인서제출구분코드
                                       * 0:확인서제출필요
                                       * 1:확인서제출
                                       */
                                     , CASE WHEN B5.CUST_NO IS NOT NULL THEN '1'                             
                                            ELSE '0'                                         
                                       END                                                                    AS CNWR_PSN_DSCD
                                       /**
                                       * 실사완료구분코드
                                       * 0:미진행
                                       * 1:진행중
                                       * 2:진행완료
                                       */                                     
                                     , CASE WHEN     B1.CUST_KND IN ('1', '3') 
                                                 AND B2.NW_PRX_YN = 'N' 
                                                 AND B4.ACT_EVL_FRCR_RMND >= 1000000 
                                                 AND B5.CUST_NO IS NOT NULL THEN   '1'  /**진행중*/
                                            WHEN B5.CUST_NO IS NOT NULL THEN       '2'  /**완료*/
                                            ELSE                                   '0'  /**미진행*/
                                       END                                                                    AS DDLG_CPLT_DSCD
                                       /**
                                       * 실사결과구분코드
                                       * 0:비보고
                                       * 1:보고대상
                                       * 2:비협조자
                                       * 9:해당없음
                                       */
                                     , CASE WHEN NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(B1.CUST_NO, B1.CUST_KND) = 'Y' THEN '1'
                                            ELSE '0'
                                       END                                                                    AS DDLG_RSL_DSCD
                                     , NULL                                                                   AS DDLG_CPLT_DT            /**실사완료일자*/
                                     , CASE WHEN     B1.CUST_KND IN ('1', '3')                                      
                                                 AND B2.NW_PRX_YN = 'N'                                      
                                                 AND B4.ACT_EVL_FRCR_RMND >= 1000000                                  
                                                 AND B5.CUST_NO IS NOT NULL THEN   'N'                                  
                                            WHEN B5.CUST_NO IS NOT NULL THEN       'Y'                                 
                                            ELSE                                   'N'                                 
                                       END                                                                    AS DDLG_CPLT_YN            /**실사완료여부 */
                                     , 'N'                                                                    AS DCM_CNFM_XST_YN         /**문서확인존재여부*/
                                     , 'N'                                                                    AS CUST_RLT_OPNN_XST_YN    /**고객관련 의견존재여부*/
                                     , CASE WHEN NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(B1.CUST_NO, B1.CUST_KND) = 'Y' AND B1.CUST_KND IN ('1', '3') THEN
                                                /**개인 고객*/
                                                CASE WHEN B1.CNTRY_CD     IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 50000 THEN 'Y'   /**FATCA는 기존 고객의 경우 5만달러 이상*/ 
                                                     WHEN B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 0     THEN 'Y'   /**FATCA는 신규 고객의 경우 5만달러 이상*/ 
                                                     ELSE 'N'
                                                END 
                                            WHEN NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(B1.CUST_NO, B1.CUST_KND) = 'Y' AND B1.CUST_KND IN ('2', '4') THEN
                                                /**법인고객*/
                                                CASE WHEN B2.NW_PRX_YN = 'N' AND B1.CNTRY_CD IN ('KR', 'US')     AND B4.ACT_EVL_FRCR_RMND >= 1000000    THEN 'Y'
                                                     WHEN B2.NW_PRX_YN = 'N' AND B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 250000     THEN 'Y'
                                                     WHEN B2.NW_PRX_YN = 'Y' AND B1.CNTRY_CD     IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 50000      THEN 'Y'
                                                     WHEN B2.NW_PRX_YN = 'Y' AND B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 0          THEN 'Y'
                                                     ELSE 'N'
                                                END
                                            ELSE 'N'
                                       END                                                                     AS RPT_OBJ_YN             /**보고대상여부*/
                                       /**
                                       *보고대상 구분코드
                                       * 00:비보고대상
                                       * 01:보고대상
                                       * 02:비협조
                                       */
                                      , CASE WHEN NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(B1.CUST_NO, B1.CUST_KND) = 'Y' AND B1.CUST_KND IN ('1', '3') THEN
                                                /**개인 고객*/
                                                CASE WHEN B1.CNTRY_CD     IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 50000    THEN '01'   /**FATCA는 기존 고객의 경우 5만달러 이상*/ 
                                                     WHEN B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 0        THEN '01'   /**FATCA는 신규 고객의 경우 5만달러 이상*/ 
                                                     ELSE '00'
                                                END 
                                            WHEN NEW_FATCA_CRS_BATCH.SELECT_DUE_RPT_YN(B1.CUST_NO, B1.CUST_KND) = 'Y' AND B1.CUST_KND IN ('2', '4') THEN
                                                /**법인고객*/
                                                CASE WHEN B2.NW_PRX_YN = 'N' AND B1.CNTRY_CD     IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 1000000    THEN '01'
                                                     WHEN B2.NW_PRX_YN = 'N' AND B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 250000     THEN '01'
                                                     WHEN B2.NW_PRX_YN = 'Y' AND B1.CNTRY_CD     IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 50000      THEN '01'
                                                     WHEN B2.NW_PRX_YN = 'Y' AND B1.CNTRY_CD NOT IN ('KR', 'US') AND B4.ACT_EVL_FRCR_RMND >= 0          THEN '01'
                                                     ELSE '00'
                                                END
                                            ELSE '00'
                                       END                                                                    AS RPT_OBJ_DSCD
                                       /**
                                       * 실사제외신청상태코드
                                       * 00:없음
                                       * 01:신청등록
                                       * 02:결재중
                                       * 03:반려
                                       * 04:완료
                                       */                                     
                                     , '00'                                                                   AS DDLG_XCN_RQS_STCD
                                     , NULL                                                                   AS DDLG_XCN_RQS_DT           /**실사제외신청일자*/
                                     , NULL                                                                   AS DDLG_XCN_PRCS_DT          /**실사제외처리일자*/
                                     , 'batch'                                                                AS FST_ID
                                     , NULL                                                                   AS FST_DT
                                     , 'batch'                                                                AS LT_ID
                                     , NULL                                                                   AS LT_DT
                                     FROM TB_BACH_FR_EST B1
                                        , TB_MAT_CUST B2
                                        , TB_MAT_CUST_INFO B3
                                        , (SELECT A1.CUST_NO
                                                , SUM(ACT_EVL_RMND)             AS ACT_EVL_RMND
                                                , SUM(A1.INT_ERN_AMT)           AS INT_ERN_AMT
                                                , SUM(A1.DVD_ERN_AMT)           AS DVD_ERN_AMT
                                                , SUM(A1.ETC_ERN_AMT)           AS ETC_ERN_AMT
                                                , SUM(A1.ASST_SLN_RDP_AMT)      AS ASST_SLN_RDP_AMT
                                                , SUM(A1.ACT_EVL_FRCR_RMND)     AS ACT_EVL_FRCR_RMND
                                                , SUM(A1.INT_ERN_FRCR_AMT)      AS INT_ERN_FRCR_AMT
                                                , SUM(A1.DVD_ERN_FRCR_AMT)      AS DVD_ERN_FRCR_AMT
                                                , SUM(A1.ETC_ERN_FRCR_AMT)      AS ETC_ERN_FRCR_AMT
                                                , SUM(ASST_SLN_RDP_FRCR_AMT)    AS ASST_SLN_RDP_FRCR_AMT
                                           FROM TB_GD_D_ACT A1
                                              , TB_GD_MAT_PRD A2
                                           WHERE A1.RPT_YM = in_rpt_ym
                                             AND A2.RPT_TRTY_DSCD = '01'
                                             AND A1.RPT_YM = A2.RPT_YM
                                             AND A1.LGRTP_CD = A2.LGRTP_CD
                                             AND A1.MIDTP_CD = A2.MIDTP_CD
                                             AND A1.SMTP_CD = A2.SMTP_CD
                                             AND A1.DETL_TP_CD = A2.DETL_TP_CD
                                             AND A1.PRD_DSCD = A2.PRD_DSCD
                                             AND A2.RPT_YN= 'Y'
                                           GROUP BY A1.CUST_NO
                                          ) B4
                                        , (SELECT DISTINCT A1.CUST_NO
                                           FROM TB_MAT_REPRS_DUE A1
                                           UNION ALL
                                           SELECT DISTINCT A1.CUST_NO
                                           FROM TB_MAT_CUST_DUE A1
                                          ) B5
                                     WHERE B1.CUST_NO = B2.CUST_NO
                                       AND B2.CUST_NO = B3.CUST_NO
                                       AND B2.LST_ACC = B3.ACC_NO
                                       AND B1.CUST_NO = B4.CUST_NO
                                       AND B1.CUST_NO = B5.CUST_NO(+)
            ;
            
            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            v_btch_prgm_step := '2.02';
            v_btch_step_nm := '[실사 대상 관리 생성]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

        EXCEPTION
            WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
                ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);   
    END;

    PROCEDURE RPT_DATA_EXE(  in_rpt_ym         IN VARCHAR2
                           , in_rpt_trty_dscd  IN VARCHAR2
                           , out_msg_cd        OUT VARCHAR2
                           , out_msg           OUT VARCHAR2               
                          )
    IS
        /******************************************************************************
        NAME:       RPT_DATA_EXE
        PURPOSE:    보고대상 마이그레이션
        REVISIONS:0
        Ver        Date        Author           Description
        ---------  ----------  ---------------  ------------------------------------
        1.0        2019-02-13                   1. Created this procedure.
        
        NOTES:
        1) 배치작업용 메인 프로그램.
        2) 파라메터
        in_rpt_ym(보고기준일자): '201806'
        ******************************************************************************/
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
                       , SUM(C1.ACT_EVL_FRCR_RMND)                                                 AS ACT_EVL_FRCR_RMND
                       , SUM(C1.INT_ERN_FRCR_AMT)                                                  AS INT_ERN_FRCR_AMT
                       , SUM(C1.DVD_ERN_FRCR_AMT)                                                  AS DVD_ERN_FRCR_AMT
                       , SUM(C1.ETC_ERN_FRCR_AMT)                                                  AS ETC_ERN_FRCR_AMT
                       , SUM(C1.ASST_SLN_RDP_FRCR_AMT)                                             AS ASST_SLN_RDP_FRCR_AMT
                       , 'Y'                                                                       AS RPT_YN
                       , C2.ACC_STAT
                       , 'batch'                                                                   AS FST_ID
                       , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                      AS FST_DT
                       , 'batch'                                                                   AS LT_ID
                       , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                      AS LT_DT 
                  FROM (SELECT B1.RPT_YM
                             , B1.RPT_TRTY_DSCD
                             , B1.CNTRY_CD
                             , B1.CUST_NO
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
                        FROM TB_GD_M_RPT_PRV B1
                           , TB_GD_D_ACT B3
                           , TB_GD_MAT_PRD B4   
                        WHERE B1.RPT_YM = in_rpt_ym
                          AND B1.RPT_TRTY_DSCD = in_rpt_trty_dscd 
                          AND B1.RPT_YM = B3.RPT_YM
                          AND B3.RPT_TRTY_DSCD = '01'
                          AND B3.RPT_YM = B4.RPT_YM
                          AND B4.RPT_TRTY_DSCD = in_rpt_trty_dscd
                          AND B3.LGRTP_CD = B4.LGRTP_CD
                          AND B3.MIDTP_CD = B4.MIDTP_CD
                          AND B3.SMTP_CD = B4.SMTP_CD
                          AND B3.DETL_TP_CD = B4.DETL_TP_CD
                          AND B3.PRD_DSCD = B4.PRD_DSCD
                          AND B4.RPT_YN= 'Y'                    
                       ) C1
                     , TB_GD_M_ACT C2
                  WHERE C2.RPT_YM = in_rpt_ym
                    AND C2.RPT_TRTY_DSCD = '01' /**보고조약별로 잔액기준일자, 환율이 다른 경우 계좌내역을 보고조약별로 생성하기 때문에*/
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
            v_btch_prgm_id := 'RPT_DATA_EXE';
            v_btch_prgm_nm:= '보고대상자 마이그레이션';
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
            FROM TB_SYS_BTCH_LOG A1
            WHERE RPT_YM = in_rpt_ym
              AND BTCH_PRGM_ID = v_btch_prgm_id
            ;
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

            /**
            * FATCA보고개인기본 삭제
            */
            DELETE FROM TB_GD_M_RPT_PRV
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
                        
            COMMIT;

            /**
            * 보고계좌기본 삭제
            */
            DELETE FROM TB_GD_M_RPT_ACNO
            WHERE RPT_YM = in_rpt_ym
              AND RPT_TRTY_DSCD = in_rpt_trty_dscd
            ;
                        
            COMMIT;
                        
            v_btch_prgm_step := '1.00';
            v_btch_step_nm := '[년도별 데이터 삭제]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);                                        
        
            /**
            *FATCA보고개인기본
            */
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
                                                      , B1.CUST_FS_NM                                                           AS CUST_FS_NM
                                                      , B1.CUST_LS_NM                                                           AS CUST_LS_NM
                                                      , B1.OSA_ADR                                                              AS OSA_ADR
                                                      , B1.OSA_ADR_CNTRY_CD                                                     AS OSA_ADR_CNTRY_CD
                                                      , B1.RPT_OBJ_DSCD                                                              
                                                      , B1.TIN_NO                                                               AS TIN_NO
                                                      , B1.RPT_XCN_YN                                                           AS RPT_XCN_YN
                                                      , B1.RMK                                                                  AS RMK
                                                      , B1.DDLG_BRCH_CD                                                         AS DDLG_BRCH_CD
                                                      , B1.DDLG_MG_EMP                                                          AS DDLG_MG_EMP                              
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
                                                            , 'batch'                                                                               AS FST_ID
                                                            , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS FST_DT
                                                            , 'batch'                                                                               AS LT_ID
                                                            , TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')                                                  AS LT_DT
                                                       FROM TB_GD_M_DDLG A1
                                                          , TB_MAT_CNTRY_DUE A2
                                                          , TB_MAT_CUST_DUE A3
                                                       WHERE A1.RPT_YM = in_rpt_ym
                                                       AND A1.CUST_NO = A2.CUST_NO
                                                       AND A1.CUST_KIND IN ('1', '3')
                                                       AND A2.RL_SEQ = 0
                                                       AND A2.CUST_NO = A3.CUST_NO
                                                       AND A1.RPT_OBJ_DSCD = '01'
                                                      ) B1
                                                    , TB_GD_M_TRTY B2
                                                 WHERE B1.CNTRY_CD = B2.CNTRY_CD
                                                   AND B2.RPT_TRTY_DSCD = in_rpt_trty_dscd
                                                   AND B2.USE_YN = 'Y'
                                                   AND B1.CNTRY_CD = B2.CNTRY_CD

            ;
            
            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            v_btch_prgm_step := '3.01';
            v_btch_step_nm := '[FATCA보고개인기본 생성]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);
        

            /**
            * 보고계좌기본 저장
            */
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
                
            END LOOP;

            v_btch_cnt  := NVL(SQL%ROWCOUNT,0);
            COMMIT;

            v_btch_prgm_step := '3.02';
            v_btch_step_nm := '[FATCA보고개인기본 생성]';
            v_end_dtm := TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS');
            CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);

        EXCEPTION
            WHEN OTHERS THEN
            
                v_stts_cod       := '99';
                out_msg_cd       := v_stts_cod;
                v_btch_prgm_step := '9_END';
                v_rmks           := '(' || v_btch_prgm_step || ') '||'ERROR '||':'||SUBSTR(SQLERRM,1,190);
                ROLLBACK;
                
                CREATE_BATCH_LOG(in_rpt_ym, in_rpt_trty_dscd,v_btch_prgm_id , v_sno, v_btch_prgm_nm, v_btch_prgm_step, v_btch_step_nm, v_btch_cnt, v_stts_cod, v_strt_dtm, v_end_dtm, v_rmks);   
    END;

END FATCA_DATA_EXE;