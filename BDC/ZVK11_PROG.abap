*&---------------------------------------------------------------------*
*& Report ZVK11_PROG
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zvk11_prog.
*no standard page heading line-size 255.

**
*include bdcrecx1_s.

TYPE-POOLS: truxs.
TABLES : tcurr.


*
*
*** Generated data section with specific formatting - DO NOT CHANGE  ***

TYPES: BEGIN OF record,
* data element: KSCHA
         kschl_001(004),
* data element: SELKZ_LIST
         selkz_01_002(001),
* data element: SELKZ_LIST
         selkz_06_003(001),
* data element: VKORG
         vkorg_004(004),
* data element: VTWEG
         vtweg_005(002),
* data element: WERKS_D
         werks_01_006(004),
* data element: MATNR
         matnr_01_007(040),
* data element: KBETR_KOND
         kbetr_01_008(016),
* data element: KMEIN
         kmein_01_009(003),
* data element: KODATAB
         datab_01_010(010),
* data element: KODATBI
         datbi_01_011(010),
       END OF record.

*** End generated data section ***

SELECTION-SCREEN : BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_file TYPE localfile.
  PARAMETERS: p_mode TYPE ctu_params-dismode DEFAULT 'E' OBLIGATORY.
SELECTION-SCREEN :END OF BLOCK b1.


DATA: it_batch TYPE STANDARD TABLE OF record,
      wa_batch TYPE record.
DATA: it_type TYPE truxs_t_text_data.
DATA : it_bdcdata TYPE STANDARD TABLE OF bdcdata,
       wa_bdcdata TYPE bdcdata,
       it_msg     TYPE STANDARD TABLE OF bdcmsgcoll,
       wa_msg     TYPE bdcmsgcoll.
*DATA: it_type TYPE truxs_t_text_data.
DATA : filename TYPE string,
       lt_table TYPE TABLE OF alsmex_tabline,
       ls_table TYPE alsmex_tabline.
DATA: lt_excel TYPE TABLE OF alsmex_tabline,
      ls_excel LIKE LINE OF lt_excel.


AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      program_name  = syst-cprog
      dynpro_number = syst-dynnr
      field_name    = 'P_FILE'
    IMPORTING
      file_name     = p_file.



START-OF-SELECTION.
  PERFORM getfile.
  PERFORM excel.
  PERFORM bdc.



*&---------------------------------------------------------------------*
*& Form getfile
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM getfile .

  filename = p_file.
  CALL FUNCTION 'ALSM_EXCEL_TO_INTERNAL_TABLE'
    EXPORTING
      filename                = p_file
      i_begin_col             = 1
      i_begin_row             = 2
      i_end_col               = 22
      i_end_row               = 999999
    TABLES
      intern                  = lt_excel
    EXCEPTIONS
      inconsistent_parameters = 1
      upload_ole              = 2
      OTHERS                  = 3.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form bdc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM bdc .



  LOOP AT it_batch INTO wa_batch.
    CLEAR it_bdcdata.
    PERFORM bdc_dynpro      USING 'SAPMV13A' '0100'.
    PERFORM bdc_field       USING 'BDC_CURSOR'
                                  'RV13A-KSCHL'.
    PERFORM bdc_field       USING 'BDC_OKCODE'
                                  '/00'.
    PERFORM bdc_field       USING 'RV13A-KSCHL'
                                  wa_batch-kschl_001.
    PERFORM bdc_dynpro      USING 'SAPLV14A' '0100'.
    PERFORM bdc_field       USING 'BDC_CURSOR'
                                  'RV130-SELKZ(06)'.
    PERFORM bdc_field       USING 'BDC_OKCODE'
                                  '=WEIT'.
    PERFORM bdc_field       USING 'RV130-SELKZ(01)'
                                 wa_batch-selkz_01_002.
    PERFORM bdc_field       USING 'RV130-SELKZ(06)'
                                  wa_batch-selkz_06_003.
    PERFORM bdc_dynpro      USING 'SAPMV13A' '1520'.
    PERFORM bdc_field       USING 'BDC_CURSOR'
                                  'RV13A-DATBI(01)'.
    PERFORM bdc_field       USING 'BDC_OKCODE'
                                  '=SICH'.
    PERFORM bdc_field       USING 'KOMG-VKORG'
                                 wa_batch-vkorg_004.
    PERFORM bdc_field       USING 'KOMG-VTWEG'
                                 wa_batch-vtweg_005.
    PERFORM bdc_field       USING 'KOMG-WERKS(01)'
                                 wa_batch-werks_01_006.
    PERFORM bdc_field       USING 'KOMG-MATNR(01)'
                                  wa_batch-matnr_01_007.
    PERFORM bdc_field       USING 'KONP-KBETR(01)'
                                  wa_batch-kbetr_01_008.
    PERFORM bdc_field       USING 'KONP-KMEIN(01)'
                                  wa_batch-kmein_01_009.
    PERFORM bdc_field       USING 'RV13A-DATAB(01)'
                                wa_batch-datab_01_010.
    PERFORM bdc_field       USING 'RV13A-DATBI(01)'
                                 wa_batch-datbi_01_011.

    CALL TRANSACTION 'VK11' USING it_bdcdata MODE p_mode
    UPDATE 'S' MESSAGES INTO it_msg.
    READ TABLE it_msg INTO DATA(ls_msg) WITH  KEY msgtyp = 'E'.
    IF sy-subrc = 0.
      MESSAGE ls_msg-msgv1 TYPE 'E'.
    ELSE.
      MESSAGE  'Saved sucessfuly' TYPE 'S'.

    ENDIF.
  ENDLOOP.
ENDFORM.



*&---------------------------------------------------------------------*
*& Form excel
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM excel .
  CLEAR wa_batch.
  LOOP AT lt_excel INTO ls_excel.
    CASE ls_excel-col.
      WHEN '0001'.
        wa_batch-kschl_001 = ls_excel-value.
      WHEN '0002'.
        wa_batch-selkz_01_002 = ls_excel-value.

      WHEN '0003'.
        wa_batch-selkz_06_003 = ls_excel-value.
      WHEN '0004'.
        wa_batch-vkorg_004 = ls_excel-value.
      WHEN '0005'.
        wa_batch-vtweg_005 = ls_excel-value.
      WHEN '0006'.
        wa_batch-werks_01_006 = ls_excel-value.

      WHEN '0007'.
        wa_batch-matnr_01_007 = ls_excel-value.
      WHEN '0008'.
        wa_batch-kbetr_01_008 = ls_excel-value.
      WHEN '0009'.
        wa_batch-kmein_01_009 = ls_excel-value.
      WHEN '0010'.
        wa_batch-datab_01_010 = ls_excel-value.
      WHEN '0011'.
        wa_batch-datbi_01_011 = ls_excel-value.


    ENDCASE.
    AT END OF row.
      APPEND wa_batch TO it_batch.
      CLEAR: ls_excel.
      CLEAR wa_batch.
    ENDAT.
  ENDLOOP.


ENDFORM.
FORM bdc_dynpro USING program dynpro.
  CLEAR wa_bdcdata.
  wa_bdcdata-program  = program.
  wa_bdcdata-dynpro   = dynpro.
  wa_bdcdata-dynbegin = 'X'.
  APPEND wa_bdcdata TO it_bdcdata.
ENDFORM.
FORM bdc_field USING fnam fval.
  CLEAR wa_bdcdata.
  wa_bdcdata-fnam = fnam.
  wa_bdcdata-fval = fval.
  APPEND wa_bdcdata TO it_bdcdata.
ENDFORM.

condition type zpr0 ke baad popup aati jisme key combination me 6 option select karte hai
to es code me 6 option kaise select ho rahi hai or kaha pe
