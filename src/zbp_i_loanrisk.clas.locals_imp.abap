CLASS lhc_Loan DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    " Global Buffers for the Save sequence
    CLASS-DATA: mt_create_buffer TYPE TABLE OF zloan_risk,
                mt_update_buffer TYPE TABLE OF zloan_risk,
                mt_delete_buffer TYPE TABLE OF zloan_risk.

  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Loan RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Loan RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Loan.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Loan.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Loan.

    METHODS read FOR READ
      IMPORTING keys FOR READ Loan RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Loan.
ENDCLASS.

CLASS lhc_Loan IMPLEMENTATION.

  METHOD get_global_authorizations.
    result-%create = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #( %tky = ls_key-%tky
                      %update = if_abap_behv=>auth-allowed
                      %delete = if_abap_behv=>auth-allowed ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD create.
LOOP AT entities INTO DATA(ls_entity).
    " 1. Map UI data to database structure
    DATA(ls_new_loan) = CORRESPONDING zloan_risk( ls_entity MAPPING FROM ENTITY ).

    " 2. Generate ID ONLY if it is truly new
    IF ls_new_loan-loan_id IS INITIAL.
       ls_new_loan-loan_id = 'LN-' && cl_abap_context_info=>get_system_time( ).
    ENDIF.

    " 3. Check if we already added this to the buffer in this loop
    IF NOT line_exists( mt_create_buffer[ loan_id = ls_new_loan-loan_id ] ).
        APPEND ls_new_loan TO mt_create_buffer.

        " 4. MAPPED is critical.
        " Fixed: Changed ls_new_record to ls_new_loan to match your DATA declaration.
        APPEND VALUE #( %cid   = ls_entity-%cid
                        LoanID = ls_new_loan-loan_id ) TO mapped-loan.
    ENDIF.
  ENDLOOP.
ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(ls_entity).
      INSERT CORRESPONDING #( ls_entity MAPPING FROM ENTITY ) INTO TABLE mt_update_buffer.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      INSERT VALUE #( loan_id = ls_key-LoanID ) INTO TABLE mt_delete_buffer.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    IF keys IS NOT INITIAL.
      SELECT * FROM zloan_risk FOR ALL ENTRIES IN @keys
        WHERE loan_id = @keys-LoanID
        INTO TABLE @DATA(lt_db_data).

      result = CORRESPONDING #( lt_db_data MAPPING TO ENTITY ).
    ENDIF.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.
ENDCLASS.

" --- SAVER CLASS STARTS HERE ---

CLASS lsc_ZI_LOANRISK DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZI_LOANRISK IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " Insert
    IF lhc_Loan=>mt_create_buffer IS NOT INITIAL.
      INSERT zloan_risk FROM TABLE @lhc_Loan=>mt_create_buffer.
    ENDIF.

    " Update
    IF lhc_Loan=>mt_update_buffer IS NOT INITIAL.
      UPDATE zloan_risk FROM TABLE @lhc_Loan=>mt_update_buffer.
    ENDIF.

    " Delete
    IF lhc_Loan=>mt_delete_buffer IS NOT INITIAL.
      DELETE zloan_risk FROM TABLE @lhc_Loan=>mt_delete_buffer.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    CLEAR: lhc_Loan=>mt_create_buffer,
           lhc_Loan=>mt_update_buffer,
           lhc_Loan=>mt_delete_buffer.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
