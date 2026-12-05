*&---------------------------------------------------------------------*
*& Report ZORDER_INFO_SYSTEM
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zorder_info_system.
*=======================================================================
*Author             :Dipak Kumar Sahoo
*Date               :11.11.2019
*Transport Request  :DEVK906558
*Description        :Order Inforrmation System Of PP
*=======================================================================
TYPE-POOLS:slis.
*=======================================================================
*T A B L E    D E C L A R A T I O N
*========================================================================
TABLES:afko,aufm,makt,resb,afru,jest,tj02.
*========================================================================
*S T R U C T U R E    D E C L A R A T I O N
*========================================================================
TYPES:BEGIN OF ty_afko,
        aufnr  TYPE afko-aufnr, "Order No
        gstrp  TYPE afko-gstrp, "Basic Start Date
        plnbez TYPE afko-plnbez, "Material Number
        rsnum  TYPE afko-rsnum, "Reservation No
        aufpl  TYPE afko-aufpl, "plan no
      END OF ty_afko,

      BEGIN OF ty_aufm,
        mblnr TYPE aufm-mblnr,
        mjahr TYPE aufm-mjahr,
        zeile TYPE aufm-zeile,
        bwart TYPE aufm-bwart, "Movement type
        matnr TYPE aufm-matnr, "Material
        werks TYPE aufm-werks, "Plant
        lgort TYPE aufm-lgort, "Sloc
        charg TYPE aufm-charg, "charg
        menge TYPE aufm-menge, "Actual Qantity
        meins TYPE aufm-meins, "Unit
        aufnr TYPE aufm-aufnr, "Oreder No
        rsnum TYPE aufm-rsnum, "Reservation No
        aufpl TYPE aufm-aufpl, "Plan No
      END OF ty_aufm,

      BEGIN OF ty_makt,
        matnr TYPE makt-matnr,
        spras TYPE makt-spras,
        maktx TYPE makt-maktx,
      END OF ty_makt,



      BEGIN OF ty_resb,
        rsnum TYPE resb-rsnum,
        rspos TYPE resb-rspos,
        rsart TYPE resb-rsart,
        matnr TYPE resb-matnr, "Component Material
        meins TYPE resb-meins, "Unit
        bdter TYPE resb-bdter, "Req Date
        bdmng TYPE resb-bdmng, "Requirement Quantity
        enmng TYPE resb-enmng, "Withdraw Quantity
        aufnr TYPE resb-aufnr, "Order No
        aufpl TYPE resb-aufpl, "Plan No
        objnr TYPE resb-objnr, "Object No
      END OF ty_resb,

      BEGIN OF ty_jest,
        objnr TYPE jest-objnr, "Object No
        stat  TYPE jest-stat, "Status
        inact TYPE jest-inact, "Indicator
      END OF ty_jest,

      BEGIN OF ty_tj02,
        istat TYPE tj02-istat, "status
        txt04 TYPE j_txt04, "Text status
      END OF ty_tj02,


      BEGIN OF ty_afru,
        rueck TYPE afru-rueck, "confirmation order no
        rmzhl TYPE afru-rmzhl, "
        aufnr TYPE afru-aufnr, "Order No
      END OF ty_afru.



TYPES:BEGIN OF ty_final,
        aufnr  TYPE aufnr, "Order No
        rueck  TYPE afru-rueck, "order confirm no
        matnr  TYPE matnr, "Material Code
        matnr1 TYPE matnr, "Component Material
        maktx  TYPE maktx, "Material Description
        bwart  TYPE aufm-bwart, "Movement type
        menge  TYPE menge_d, "Actual Quantity
        bdter  TYPE bdter, "Req Date
        bdmng  TYPE bdmng, "Requirement Quantity
        enmng  TYPE enmng, "Withdraw Qantity
        meins  TYPE meins, "Unit
        charg  TYPE charg_d, "Batch
        rspos  TYPE resb-rspos, "Item No
        werks  TYPE werks_d, "Plant
        lgort  TYPE lgort_d, "Sloc
        txt04  TYPE j_txt04, "Status Text

      END OF ty_final.


*==================================================================
*D A T A  D E C L A R A T I O N
*===================================================================
DATA:it_afko     TYPE TABLE OF ty_afko,
     wa_afko     TYPE ty_afko,
     it_resb     TYPE TABLE OF ty_resb,
     wa_resb     TYPE ty_resb,
     it_makt     TYPE TABLE OF ty_makt,
     wa_makt     TYPE ty_makt,
     it_aufm     TYPE TABLE OF ty_aufm,
     wa_aufm     TYPE ty_aufm,
     it_afru     TYPE TABLE OF ty_afru,
     wa_afru     TYPE ty_afru,
     it_final    TYPE TABLE OF ty_final,
     wa_final    TYPE ty_final,
     it_fieldcat TYPE slis_t_fieldcat_alv,
     wa_fieldcat TYPE slis_fieldcat_alv,
     wa_layout   TYPE slis_layout_alv,
     wa_variant  TYPE disvariant.
DATA:it_jest TYPE TABLE OF ty_jest,
     wa_jest TYPE ty_jest,
     it_tj02 TYPE TABLE OF ty_tj02,
     wa_tj02 TYPE ty_tj02.
DATA: lt_sort TYPE  slis_t_sortinfo_alv.

DATA: wa_sort TYPE slis_sortinfo_alv.
*=========================================================================
*S E L E C T I O N    S C R E E N
*=========================================================================
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
SELECT-OPTIONS:s_aufnr FOR afko-aufnr,
               s_plnbez FOR afko-plnbez,
               s_gstrp  FOR afko-gstrp OBLIGATORY.
SELECTION-SCREEN BEGIN OF LINE.
SELECTION-SCREEN COMMENT 1(79) TEXT-002.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK b1.
*=========================================================================
*E V E N T S
*=========================================================================
START-OF-SELECTION.
  PERFORM fetchdata.
  PERFORM filldata.
  PERFORM fieldcat.
  PERFORM layout.
  wa_variant-report = sy-repid.
  PERFORM display.
*&---------------------------------------------------------------------*
*&      Form  FETCHDATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM fetchdata .
  SELECT aufnr
         gstrp
         plnbez
         rsnum
         aufpl
    FROM afko INTO CORRESPONDING FIELDS OF TABLE it_afko
    WHERE aufnr IN s_aufnr
    AND gstrp IN s_gstrp
    AND plnbez IN s_plnbez.

  IF sy-subrc NE 0.
    MESSAGE 'Invalid Data' TYPE 'E'.
  ENDIF.

  IF it_afko[] IS NOT INITIAL.
*-------------->order confirmation
    SELECT rueck
           rmzhl
           aufnr
      FROM afru INTO CORRESPONDING FIELDS OF TABLE it_afru FOR ALL ENTRIES IN it_afko
      WHERE aufnr EQ it_afko-aufnr.


    SELECT mblnr
           mjahr
           zeile
           bwart
           matnr
           werks
           lgort
           charg
           menge
           meins
           aufnr
           rsnum
           aufpl
      FROM aufm INTO CORRESPONDING FIELDS OF TABLE it_aufm FOR ALL ENTRIES IN it_afko
      WHERE aufnr EQ it_afko-aufnr
      AND aufpl EQ it_afko-aufpl.
    IF sy-subrc = 0.
      SORT it_aufm BY bwart matnr aufnr.
      SELECT matnr
             spras
             maktx
           FROM makt INTO CORRESPONDING FIELDS OF TABLE it_makt FOR ALL ENTRIES IN it_aufm
           WHERE matnr EQ it_aufm-matnr.
    ENDIF.



    SELECT rsnum
           rspos
           rsart
           matnr
           meins
          bdter
          bdmng
          enmng
          aufpl
          aufnr
          objnr
      FROM resb INTO CORRESPONDING FIELDS OF TABLE it_resb FOR ALL ENTRIES IN it_aufm
      WHERE aufnr EQ it_aufm-aufnr
      AND aufpl EQ it_aufm-aufpl
      AND rsnum EQ it_aufm-rsnum.
    IF sy-subrc = 0.
      SORT it_resb BY aufnr matnr.
      SELECT objnr
             stat
             inact
        FROM jest INTO CORRESPONDING FIELDS OF TABLE it_jest FOR ALL ENTRIES IN it_resb
        WHERE objnr EQ it_resb-objnr
        AND inact NE 'X'.
*      IF sy-subrc = 0.
*        SELECT istat
*               txt04
*             FROM tj02 INTO CORRESPONDING FIELDS OF TABLE it_tj02 FOR ALL ENTRIES IN it_jest
*          WHERE istat EQ it_jest-stat.
*      ENDIF.
    ENDIF.


  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  Filldata
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM filldata .
  LOOP AT it_aufm INTO wa_aufm.
    wa_final-aufnr = wa_aufm-aufnr."order No
    READ TABLE it_afru INTO wa_afru WITH KEY aufnr = wa_aufm-aufnr.
    IF sy-subrc = 0.
      wa_final-rueck = wa_afru-rueck."Confirmation Order
    ENDIF.
    wa_final-matnr = wa_aufm-matnr."Material code
    wa_final-menge = wa_aufm-menge."Actualquantity
    wa_final-bwart = wa_aufm-bwart."Movement Type
    IF wa_aufm-bwart = '101'.
      IF wa_aufm-meins = 'ST'.
        wa_aufm-meins = 'PC'.
        wa_final-meins = wa_aufm-meins."Unit
      ELSE.
        wa_final-meins = wa_aufm-meins."Unit
      ENDIF.
    ENDIF.
    wa_final-charg = wa_aufm-charg."Batch
    wa_final-werks = wa_aufm-werks."Plant
    wa_final-lgort = wa_aufm-lgort."Sloc
    READ TABLE it_resb INTO wa_resb WITH KEY aufnr = wa_aufm-aufnr  matnr = wa_aufm-matnr BINARY SEARCH.
    IF sy-subrc = 0.
      wa_final-matnr1 = wa_resb-matnr."Component material
      IF wa_resb-meins = 'ST'.
        wa_resb-meins = 'PC'.
        wa_final-meins  = wa_resb-meins."Unit
      ELSE.
        wa_final-meins  = wa_resb-meins."Unit
      ENDIF.
      wa_final-bdter = wa_resb-bdter."REq date
      wa_final-bdmng = wa_resb-bdmng."Req quantity
      wa_final-enmng = wa_resb-enmng."Withdraw
      wa_final-rspos = wa_resb-rspos."Item No
      READ TABLE it_jest INTO wa_jest WITH KEY objnr =  wa_resb-objnr.
      IF sy-subrc = 0.
        wa_tj02-istat = wa_jest-stat.
        wa_tj02-txt04 = 'REL'.
      ENDIF.
      wa_final-txt04 = wa_tj02-txt04.
    ENDIF.
    READ TABLE it_makt INTO wa_makt WITH KEY matnr = wa_aufm-matnr.
    IF sy-subrc = 0.
      wa_final-maktx = wa_makt-maktx."Material descr
    ENDIF.

    APPEND wa_final TO it_final.
    CLEAR:wa_aufm,wa_makt,wa_resb,wa_final,wa_afru,wa_tj02,wa_jest.
  ENDLOOP.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  FIELDCAT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM fieldcat .

  wa_fieldcat-fieldname  = 'AUFNR'." Fieldname in the data table
  wa_fieldcat-col_pos = 1.
  wa_fieldcat-seltext_l = 'Order No'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'RUECK'." Fieldname in the data table
  wa_fieldcat-col_pos = 2.
  wa_fieldcat-seltext_l = 'Order Confirmation No'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'MATNR'." Fieldname in the data table
  wa_fieldcat-col_pos = 3.
  wa_fieldcat-seltext_l = 'Material Code'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'MATNR1'." Fieldname in the data table
  wa_fieldcat-col_pos = 4.
  wa_fieldcat-seltext_l = 'Component Material'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'MAKTX'." Fieldname in the data table
  wa_fieldcat-col_pos = 5.
  wa_fieldcat-seltext_l = 'Material Decription'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.


  wa_fieldcat-fieldname  = 'BWART'." Fieldname in the data table
  wa_fieldcat-col_pos = 6.
  wa_fieldcat-seltext_l = 'Movement Type'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.


  wa_fieldcat-fieldname  = 'MENGE'." Fieldname in the data table
  wa_fieldcat-do_sum = 'X'.
  wa_fieldcat-col_pos = 7.
  wa_fieldcat-seltext_l = 'Actual Quantity'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'BDTER'." Fieldname in the data table
  wa_fieldcat-col_pos = 8.
  wa_fieldcat-seltext_l = 'Requirement Date'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'BDMNG'." Fieldname in the data table
  wa_fieldcat-do_sum = 'X'.
  wa_fieldcat-col_pos = 9.
  wa_fieldcat-seltext_l = 'Requirement Quantity'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'ENMNG'." Fieldname in the data table
  wa_fieldcat-do_sum = 'X'.
  wa_fieldcat-col_pos = 10.
  wa_fieldcat-seltext_l = 'Withdraw Quanity'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'MEINS'." Fieldname in the data table
  wa_fieldcat-col_pos = 11.
  wa_fieldcat-seltext_l = 'Unit'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'CHARG'." Fieldname in the data table
  wa_fieldcat-col_pos = 12.
  wa_fieldcat-seltext_l = 'Batch'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

*

  wa_fieldcat-fieldname  = 'RSPOS'." Fieldname in the data table
  wa_fieldcat-col_pos = 14.
  wa_fieldcat-seltext_l = 'Item No'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'WERKS'." Fieldname in the data table
  wa_fieldcat-col_pos = 15.
  wa_fieldcat-seltext_l = 'Plant'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'LGORT'." Fieldname in the data table
  wa_fieldcat-col_pos = 16.
  wa_fieldcat-seltext_l = 'Storage Loc'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname  = 'TXT04'." Fieldname in the data table
  wa_fieldcat-col_pos = 17.
  wa_fieldcat-seltext_l = 'Status'.
  wa_fieldcat-tabname = 'IT_FINAL'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.




  wa_sort-spos = 1.
  wa_sort-fieldname = 'AUFNR'.
  wa_sort-tabname = 'IT_FINAL'.
  wa_sort-up = 'X'.
  APPEND wa_sort TO lt_sort.
  CLEAR wa_sort.


  wa_sort-spos = 2.
  wa_sort-fieldname = 'RUECK'.
  wa_sort-tabname = 'IT_FINAL'.
  wa_sort-up = 'X'.
  APPEND wa_sort TO lt_sort.
  CLEAR wa_sort.

  wa_sort-spos = 6.
  wa_sort-fieldname = 'BWART'.
  wa_sort-tabname = 'IT_FINAL'.
  wa_sort-up = 'X'.
  APPEND wa_sort TO lt_sort.
  CLEAR wa_sort.

*  wa_sort-spos      = 7.
*  wa_sort-fieldname = 'MENGE'.
*  wa_sort-subtot    = 'X'. "subtotals any totals column by this field
*  wa_sort-tabname = 'IT_FINAL'.
*  APPEND wa_sort TO lt_sort.
*  CLEAR wa_sort.
*
*
*  wa_sort-spos      = 9.
*  wa_sort-fieldname = 'BDMNG'.
*  wa_sort-subtot    = 'X'. "subtotals any totals column by this field
*  wa_sort-tabname = 'IT_FINAL'.
*  APPEND wa_sort TO lt_sort.
*  CLEAR wa_sort.
*
*  wa_sort-spos      = 10.
*  wa_sort-fieldname = 'ENMNG'.
*  wa_sort-subtot    = 'X'. "subtotals any totals column by this field
*  wa_sort-tabname = 'IT_FINAL'.
*  APPEND wa_sort TO lt_sort.
*  CLEAR wa_sort.




ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  LAYOUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM layout .
  wa_layout-zebra = abap_true.
  wa_layout-colwidth_optimize = abap_true.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  DISPLAY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM display .
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
*     I_INTERFACE_CHECK       = ' '
*     I_BYPASSING_BUFFER      = ' '
*     I_BUFFER_ACTIVE         = ' '
      i_callback_program      = sy-repid
*     I_CALLBACK_PF_STATUS_SET          = ' '
      i_callback_user_command = 'USER_COMMAND'
      i_callback_top_of_page  = 'TOP_OF_PAGE'
*     I_CALLBACK_HTML_TOP_OF_PAGE       = ' '
*     I_CALLBACK_HTML_END_OF_LIST       = ' '
*     I_STRUCTURE_NAME        =
*     I_BACKGROUND_ID         = ' '
*     I_GRID_TITLE            =
*     I_GRID_SETTINGS         =
      is_layout               = wa_layout
      it_fieldcat             = it_fieldcat
*     IT_EXCLUDING            =
*     IT_SPECIAL_GROUPS       =
      it_sort                 = lt_sort[]
*     IT_FILTER               =
*     IS_SEL_HIDE             =
*     I_DEFAULT               = 'X'
      i_save                  = 'X'
      is_variant              = wa_variant
*     IT_EVENTS               =
*     IT_EVENT_EXIT           =
*     IS_PRINT                =
*     IS_REPREP_ID            =
*     I_SCREEN_START_COLUMN   = 0
*     I_SCREEN_START_LINE     = 0
*     I_SCREEN_END_COLUMN     = 0
*     I_SCREEN_END_LINE       = 0
*     I_HTML_HEIGHT_TOP       = 0
*     I_HTML_HEIGHT_END       = 0
*     IT_ALV_GRAPHICS         =
*     IT_HYPERLINK            =
*     IT_ADD_FIELDCAT         =
*     IT_EXCEPT_QINFO         =
*     IR_SALV_FULLSCREEN_ADAPTER        =
* IMPORTING
*     E_EXIT_CAUSED_BY_CALLER =
*     ES_EXIT_CAUSED_BY_USER  =
    TABLES
      t_outtab                = it_final[]
    EXCEPTIONS
      program_error           = 1
      OTHERS                  = 2.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  TOP_OF_PAGE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM top_of_page.

*ALV Header declarations
  DATA: t_header      TYPE slis_t_listheader,
        wa_header     TYPE slis_listheader,
        wa_header1    TYPE slis_listheader,
        wa_header2    TYPE slis_listheader,

        t_line        LIKE wa_header-info,
        ld_lines      TYPE i,
        ld_linesc(10) TYPE c.

* Title
  wa_header-typ  = 'H'.
  wa_header1-typ  = 'H'.
  wa_header2-typ  = 'H'.
*  wa_header-info = 'EKKO Table Report'.
  wa_header-info = 'ICHIBAN CROP SCIENCE LTD.'.
  wa_header1-info =  sy-uname.

  APPEND wa_header TO t_header.
  APPEND wa_header1 TO t_header.
  wa_header-typ  = 'A'.
  wa_header-info = t_line.
  APPEND wa_header TO t_header.
  CLEAR: wa_header, t_line.

* Date
  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = t_header.
*                  =



ENDFORM.                    "TOP_OF_PAGE
