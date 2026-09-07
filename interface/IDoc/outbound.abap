*&---------------------------------------------------------------------*
*& Report ZEMP_DATABASE_TO_CONTAINER
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZEMP_DATABASE_TO_CONTAINER.

START-OF-SELECTION.

* Get data from table
SELECT *
  FROM zhrempmaster
  INTO TABLE @DATA(lt_emp).

DATA ls_control TYPE edidc.

* Control Record
ls_control-mestyp = 'ZEMP_MASTER'.
ls_control-idoctp = 'ZIDOC_EMP_MASTER'.
ls_control-sndprt = 'LS'.
ls_control-sndprn = 'SENDER'.
ls_control-rcvpor = 'A000000015'. " port no
ls_control-rcvprt = 'LS'.
ls_control-rcvprn = 'RECEIVER'.

* Segment Fill
DATA: ls_seg   TYPE zseg_emp_master,
      ls_edidd TYPE edidd,
      lt_edidd TYPE STANDARD TABLE OF edidd.

LOOP AT lt_emp INTO DATA(ls_emp).

  CLEAR ls_seg.

  ls_seg-emp_id     = ls_emp-emp_id.
  ls_seg-emp_name   = ls_emp-emp_name.
  ls_seg-emp_add    = ls_emp-emp_add.
  ls_seg-emp_mobile = ls_emp-emp_mobile.

  CLEAR ls_edidd.

  ls_edidd-segnam = 'ZSEG_EMP_MASTER'.

  MOVE ls_seg TO ls_edidd-sdata.

  APPEND ls_edidd TO lt_edidd.

ENDLOOP.

*---------------------------------------------------------------------*
* IDOC CREATE
*---------------------------------------------------------------------*
DATA: lt_comm TYPE STANDARD TABLE OF edidc,
      ls_comm TYPE edidc.

CALL FUNCTION 'MASTER_IDOC_DISTRIBUTE'
  EXPORTING
    master_idoc_control        = ls_control
  TABLES
    communication_idoc_control = lt_comm
    master_idoc_data           = lt_edidd.

*---------------------------------------------------------------------*
* >>> YAHAN SE IDOC NUMBER DISPLAY KARNA HAI <<<
*---------------------------------------------------------------------*
IF sy-subrc = 0.

  COMMIT WORK.

  READ TABLE lt_comm INTO ls_comm INDEX 1.
  IF sy-subrc = 0.
    WRITE: / 'IDoc Number :', ls_comm-docnum.
  ENDIF.

ELSE.

  WRITE: / 'IDoc Creation Failed'.

ENDIF.
