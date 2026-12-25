import { ApplicationApiService as api } from "../lib/ApplicationApi.service";
const injectedRtkApi = api.injectEndpoints({
  endpoints: (build) => ({
    attendanceMonth: build.query<
      AttendanceMonthApiResponse,
      AttendanceMonthApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/attendance`,
        params: {
          month: queryArg.month,
          kind: queryArg.kind,
        },
      }),
    }),
    attendanceDelete: build.mutation<
      AttendanceDeleteApiResponse,
      AttendanceDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/attendance/${queryArg.tierId}/${queryArg.date}`,
        method: "DELETE",
      }),
    }),
    attendanceSet: build.mutation<
      AttendanceSetApiResponse,
      AttendanceSetApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/attendance/${queryArg.tierId}/${queryArg.date}`,
        method: "PUT",
        body: queryArg.setAttendanceRequest,
      }),
    }),
    authChangePassword: build.mutation<
      AuthChangePasswordApiResponse,
      AuthChangePasswordApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/auth/change-password`,
        method: "POST",
        body: queryArg.changePasswordRequest,
      }),
    }),
    authLogin: build.mutation<AuthLoginApiResponse, AuthLoginApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/auth/login`,
        method: "POST",
        body: queryArg.loginRequest,
      }),
    }),
    authLogout: build.mutation<AuthLogoutApiResponse, AuthLogoutApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/auth/logout`,
        method: "POST",
        body: queryArg.logoutRequest,
      }),
    }),
    authMe: build.query<AuthMeApiResponse, AuthMeApiArg>({
      query: () => ({ url: `/api/v1/auth/me` }),
    }),
    authUpdateLanguage: build.mutation<
      AuthUpdateLanguageApiResponse,
      AuthUpdateLanguageApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/auth/me/language`,
        method: "PUT",
        body: queryArg.updateLanguageRequest,
      }),
    }),
    authRefresh: build.mutation<AuthRefreshApiResponse, AuthRefreshApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/auth/refresh`,
        method: "POST",
        body: queryArg.refreshRequest,
      }),
    }),
    cashAdvancesForCash: build.query<
      CashAdvancesForCashApiResponse,
      CashAdvancesForCashApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-advances`,
        params: {
          month: queryArg.month,
          siteId: queryArg.siteId,
          holderUserId: queryArg.holderUserId,
          tierId: queryArg.tierId,
          q: queryArg.q,
        },
      }),
    }),
    cashBoxesOpen: build.mutation<
      CashBoxesOpenApiResponse,
      CashBoxesOpenApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes`,
        method: "POST",
        body: queryArg.openCashBoxRequest,
      }),
    }),
    cashBoxesEligibleHolders: build.query<
      CashBoxesEligibleHoldersApiResponse,
      CashBoxesEligibleHoldersApiArg
    >({
      query: () => ({ url: `/api/v1/cash-boxes/eligible-holders` }),
    }),
    cashBoxesFilters: build.query<
      CashBoxesFiltersApiResponse,
      CashBoxesFiltersApiArg
    >({
      query: () => ({ url: `/api/v1/cash-boxes/filters` }),
    }),
    cashBoxesMine: build.query<CashBoxesMineApiResponse, CashBoxesMineApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/mine`,
        params: {
          includeClosed: queryArg.includeClosed,
        },
      }),
    }),
    cashBoxesGet: build.query<CashBoxesGetApiResponse, CashBoxesGetApiArg>({
      query: (queryArg) => ({ url: `/api/v1/cash-boxes/${queryArg.boxId}` }),
    }),
    cashBoxesClose: build.mutation<
      CashBoxesCloseApiResponse,
      CashBoxesCloseApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/close`,
        method: "POST",
      }),
    }),
    cashExpensesCreate: build.mutation<
      CashExpensesCreateApiResponse,
      CashExpensesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses`,
        method: "POST",
        body: queryArg.createCashExpenseRequest,
      }),
    }),
    cashExpensesGet: build.query<
      CashExpensesGetApiResponse,
      CashExpensesGetApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}`,
      }),
    }),
    cashExpensesUpdate: build.mutation<
      CashExpensesUpdateApiResponse,
      CashExpensesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}`,
        method: "PUT",
        body: queryArg.updateCashExpenseRequest,
      }),
    }),
    cashControlApprove: build.mutation<
      CashControlApproveApiResponse,
      CashControlApproveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/approve`,
        method: "POST",
        body: queryArg.approveCashExpenseBody,
      }),
    }),
    cashExpensesCancel: build.mutation<
      CashExpensesCancelApiResponse,
      CashExpensesCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/cancel`,
        method: "POST",
        body: queryArg.cancelCashExpenseBody,
      }),
    }),
    cashExpensesMove: build.mutation<
      CashExpensesMoveApiResponse,
      CashExpensesMoveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/move`,
        method: "POST",
        body: queryArg.moveCashExpenseRequest,
      }),
    }),
    cashPhotosCreate: build.mutation<
      CashPhotosCreateApiResponse,
      CashPhotosCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/photos`,
        method: "POST",
        body: queryArg.createPhotoRequest,
      }),
    }),
    cashPhotosDelete: build.mutation<
      CashPhotosDeleteApiResponse,
      CashPhotosDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/photos/${queryArg.photoId}`,
        method: "DELETE",
      }),
    }),
    cashControlReject: build.mutation<
      CashControlRejectApiResponse,
      CashControlRejectApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/reject`,
        method: "POST",
        body: queryArg.reviewCashExpenseBody,
      }),
    }),
    cashControlRequestInfo: build.mutation<
      CashControlRequestInfoApiResponse,
      CashControlRequestInfoApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/request-info`,
        method: "POST",
        body: queryArg.reviewCashExpenseBody,
      }),
    }),
    cashExpensesResubmit: build.mutation<
      CashExpensesResubmitApiResponse,
      CashExpensesResubmitApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/resubmit`,
        method: "POST",
        body: queryArg.resubmitCashExpenseBody,
      }),
    }),
    cashControlUndoReview: build.mutation<
      CashControlUndoReviewApiResponse,
      CashControlUndoReviewApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/expenses/${queryArg.expenseId}/undo-review`,
        method: "POST",
        body: queryArg.reviewCashExpenseBody,
      }),
    }),
    cashFundingsCreate: build.mutation<
      CashFundingsCreateApiResponse,
      CashFundingsCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/fundings`,
        method: "POST",
        body: queryArg.createCashFundingRequest,
      }),
    }),
    cashFundingsCancel: build.mutation<
      CashFundingsCancelApiResponse,
      CashFundingsCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/fundings/${queryArg.fundingId}/cancel`,
        method: "POST",
        body: queryArg.cancelCashFundingBody,
      }),
    }),
    cashFundingsConfirm: build.mutation<
      CashFundingsConfirmApiResponse,
      CashFundingsConfirmApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/fundings/${queryArg.fundingId}/confirm`,
        method: "POST",
      }),
    }),
    cashFundingsDispute: build.mutation<
      CashFundingsDisputeApiResponse,
      CashFundingsDisputeApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/fundings/${queryArg.fundingId}/dispute`,
        method: "POST",
        body: queryArg.disputeCashFundingBody,
      }),
    }),
    cashBoxesLedger: build.query<
      CashBoxesLedgerApiResponse,
      CashBoxesLedgerApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/ledger`,
        params: {
          month: queryArg.month,
          from: queryArg["from"],
          to: queryArg.to,
          kind: queryArg.kind,
          categoryId: queryArg.categoryId,
          status: queryArg.status,
          noProof: queryArg.noProof,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    cashReturnsCreate: build.mutation<
      CashReturnsCreateApiResponse,
      CashReturnsCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/returns`,
        method: "POST",
        body: queryArg.createCashReturnRequest,
      }),
    }),
    cashReturnsCreateObserved: build.mutation<
      CashReturnsCreateObservedApiResponse,
      CashReturnsCreateObservedApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/returns/observed`,
        method: "POST",
        body: queryArg.observedCashReturnRequest,
      }),
    }),
    cashReturnsCancel: build.mutation<
      CashReturnsCancelApiResponse,
      CashReturnsCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/returns/${queryArg.returnId}/cancel`,
        method: "POST",
        body: queryArg.cashReturnReasonBody,
      }),
    }),
    cashReturnsConfirm: build.mutation<
      CashReturnsConfirmApiResponse,
      CashReturnsConfirmApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/returns/${queryArg.returnId}/confirm`,
        method: "POST",
      }),
    }),
    cashReturnsDispute: build.mutation<
      CashReturnsDisputeApiResponse,
      CashReturnsDisputeApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/returns/${queryArg.returnId}/dispute`,
        method: "POST",
        body: queryArg.cashReturnReasonBody,
      }),
    }),
    cashBoxesSetThreshold: build.mutation<
      CashBoxesSetThresholdApiResponse,
      CashBoxesSetThresholdApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-boxes/${queryArg.boxId}/threshold`,
        method: "PUT",
        body: queryArg.updateCashThresholdRequest,
      }),
    }),
    cashCategoriesList: build.query<
      CashCategoriesListApiResponse,
      CashCategoriesListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-categories`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    cashCategoriesCreate: build.mutation<
      CashCategoriesCreateApiResponse,
      CashCategoriesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-categories`,
        method: "POST",
        body: queryArg.createCashCategoryRequest,
      }),
    }),
    cashCategoriesUpdate: build.mutation<
      CashCategoriesUpdateApiResponse,
      CashCategoriesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-categories/${queryArg.categoryId}`,
        method: "PUT",
        body: queryArg.updateCashCategoryRequest,
      }),
    }),
    cashCategoriesActivate: build.mutation<
      CashCategoriesActivateApiResponse,
      CashCategoriesActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-categories/${queryArg.categoryId}/activate`,
        method: "POST",
      }),
    }),
    cashCategoriesDeactivate: build.mutation<
      CashCategoriesDeactivateApiResponse,
      CashCategoriesDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-categories/${queryArg.categoryId}/deactivate`,
        method: "POST",
      }),
    }),
    cashControlList: build.query<
      CashControlListApiResponse,
      CashControlListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-expenses`,
        params: {
          status: queryArg.status,
          holderUserId: queryArg.holderUserId,
          siteId: queryArg.siteId,
          categoryId: queryArg.categoryId,
          from: queryArg["from"],
          to: queryArg.to,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    cashControlApproveBatch: build.mutation<
      CashControlApproveBatchApiResponse,
      CashControlApproveBatchApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-expenses/approve`,
        method: "POST",
        body: queryArg.approveCashExpensesRequest,
      }),
    }),
    cashExpenseChecksCheck: build.query<
      CashExpenseChecksCheckApiResponse,
      CashExpenseChecksCheckApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-expenses/check`,
        params: {
          date: queryArg.date,
          amount: queryArg.amount,
          categoryId: queryArg.categoryId,
          tierId: queryArg.tierId,
          beneficiaryName: queryArg.beneficiaryName,
          excludeExpenseId: queryArg.excludeExpenseId,
        },
      }),
    }),
    cashHoldersList: build.query<
      CashHoldersListApiResponse,
      CashHoldersListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-holders`,
        params: {
          siteId: queryArg.siteId,
          includeClosed: queryArg.includeClosed,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    cashPhotosDownload: build.query<
      CashPhotosDownloadApiResponse,
      CashPhotosDownloadApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-photos/${queryArg.photoId}/content`,
      }),
    }),
    cashPhotosUpload: build.mutation<
      CashPhotosUploadApiResponse,
      CashPhotosUploadApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/cash-photos/${queryArg.photoId}/content`,
        method: "PUT",
        body: queryArg.body,
      }),
    }),
    orderSuggestionsPrices: build.query<
      OrderSuggestionsPricesApiResponse,
      OrderSuggestionsPricesApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/order-suggestions/prices`,
        method: "POST",
        body: queryArg.orderPreviewRequest,
      }),
    }),
    orderSuggestionsLastSuppliers: build.query<
      OrderSuggestionsLastSuppliersApiResponse,
      OrderSuggestionsLastSuppliersApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/order-suggestions/suppliers`,
        params: {
          productId: queryArg.productId,
        },
      }),
    }),
    payrollMonth: build.query<PayrollMonthApiResponse, PayrollMonthApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll`,
        params: {
          month: queryArg.month,
          kind: queryArg.kind,
        },
      }),
    }),
    payrollBonus: build.mutation<PayrollBonusApiResponse, PayrollBonusApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll/bonus`,
        method: "POST",
        body: queryArg.payrollBonusRequest,
      }),
    }),
    cashAdvancesForPayroll: build.query<
      CashAdvancesForPayrollApiResponse,
      CashAdvancesForPayrollApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/cash-advances`,
        params: {
          month: queryArg.month,
          siteId: queryArg.siteId,
          holderUserId: queryArg.holderUserId,
          tierId: queryArg.tierId,
          q: queryArg.q,
        },
      }),
    }),
    payrollExport: build.query<PayrollExportApiResponse, PayrollExportApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll/export`,
        params: {
          month: queryArg.month,
          kind: queryArg.kind,
        },
      }),
    }),
    payrollGenerate: build.mutation<
      PayrollGenerateApiResponse,
      PayrollGenerateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/generate`,
        method: "POST",
        body: queryArg.generatePayrollRequest,
      }),
    }),
    payrollCreate: build.mutation<
      PayrollCreateApiResponse,
      PayrollCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/payslips`,
        method: "POST",
        body: queryArg.createPayslipRequest,
      }),
    }),
    payrollDelete: build.mutation<
      PayrollDeleteApiResponse,
      PayrollDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/payslips/${queryArg.payslipId}`,
        method: "DELETE",
      }),
    }),
    payrollGet: build.query<PayrollGetApiResponse, PayrollGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll/payslips/${queryArg.payslipId}`,
      }),
    }),
    payrollUpdate: build.mutation<
      PayrollUpdateApiResponse,
      PayrollUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/payslips/${queryArg.payslipId}`,
        method: "PUT",
        body: queryArg.updatePayslipRequest,
      }),
    }),
    payrollPay: build.mutation<PayrollPayApiResponse, PayrollPayApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll/payslips/${queryArg.payslipId}/pay`,
        method: "POST",
        body: queryArg.payPayslipRequest,
      }),
    }),
    unitRatesList: build.query<UnitRatesListApiResponse, UnitRatesListApiArg>({
      query: () => ({ url: `/api/v1/payroll/unit-rates` }),
    }),
    unitRatesCreate: build.mutation<
      UnitRatesCreateApiResponse,
      UnitRatesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/unit-rates`,
        method: "POST",
        body: queryArg.createUnitRateRequest,
      }),
    }),
    unitRatesDelete: build.mutation<
      UnitRatesDeleteApiResponse,
      UnitRatesDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/unit-rates/${queryArg.unitRateId}`,
        method: "DELETE",
      }),
    }),
    unitRatesUpdate: build.mutation<
      UnitRatesUpdateApiResponse,
      UnitRatesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/unit-rates/${queryArg.unitRateId}`,
        method: "PUT",
        body: queryArg.updateUnitRateRequest,
      }),
    }),
    payrollGetSettings: build.query<
      PayrollGetSettingsApiResponse,
      PayrollGetSettingsApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/workers/${queryArg.tierId}`,
      }),
    }),
    payrollSetSettings: build.mutation<
      PayrollSetSettingsApiResponse,
      PayrollSetSettingsApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/workers/${queryArg.tierId}`,
        method: "PUT",
        body: queryArg.setTierPayRequest,
      }),
    }),
    payrollHistory: build.query<
      PayrollHistoryApiResponse,
      PayrollHistoryApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/payroll/workers/${queryArg.tierId}/payslips`,
      }),
    }),
    payrollTasks: build.query<PayrollTasksApiResponse, PayrollTasksApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/payroll/workers/${queryArg.tierId}/tasks`,
        params: {
          month: queryArg.month,
        },
      }),
    }),
    productsList: build.query<ProductsListApiResponse, ProductsListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/products`,
        params: {
          q: queryArg.q,
          category: queryArg.category,
          isActive: queryArg.isActive,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
          missingPrice: queryArg.missingPrice,
        },
      }),
    }),
    productsCreate: build.mutation<
      ProductsCreateApiResponse,
      ProductsCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/products`,
        method: "POST",
        body: queryArg.createProductRequest,
      }),
    }),
    productsGet: build.query<ProductsGetApiResponse, ProductsGetApiArg>({
      query: (queryArg) => ({ url: `/api/v1/products/${queryArg.productId}` }),
    }),
    productsUpdate: build.mutation<
      ProductsUpdateApiResponse,
      ProductsUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/products/${queryArg.productId}`,
        method: "PUT",
        body: queryArg.updateProductRequest,
      }),
    }),
    productsActivate: build.mutation<
      ProductsActivateApiResponse,
      ProductsActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/products/${queryArg.productId}/activate`,
        method: "POST",
      }),
    }),
    productsDeactivate: build.mutation<
      ProductsDeactivateApiResponse,
      ProductsDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/products/${queryArg.productId}/deactivate`,
        method: "POST",
      }),
    }),
    referenceWilayas: build.query<
      ReferenceWilayasApiResponse,
      ReferenceWilayasApiArg
    >({
      query: () => ({ url: `/api/v1/reference/wilayas` }),
    }),
    referenceCommunes: build.query<
      ReferenceCommunesApiResponse,
      ReferenceCommunesApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/reference/wilayas/${queryArg.code}/communes`,
      }),
    }),
    requestStatusesGet: build.query<
      RequestStatusesGetApiResponse,
      RequestStatusesGetApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    requestStatusesCreate: build.mutation<
      RequestStatusesCreateApiResponse,
      RequestStatusesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/sub-statuses`,
        method: "POST",
        body: queryArg.createSubStatusRequest,
      }),
    }),
    requestStatusesDelete: build.mutation<
      RequestStatusesDeleteApiResponse,
      RequestStatusesDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/sub-statuses/${queryArg.subStatusId}`,
        method: "DELETE",
      }),
    }),
    requestStatusesUpdate: build.mutation<
      RequestStatusesUpdateApiResponse,
      RequestStatusesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/sub-statuses/${queryArg.subStatusId}`,
        method: "PUT",
        body: queryArg.updateSubStatusRequest,
      }),
    }),
    requestStatusesActivate: build.mutation<
      RequestStatusesActivateApiResponse,
      RequestStatusesActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/sub-statuses/${queryArg.subStatusId}/activate`,
        method: "POST",
      }),
    }),
    requestStatusesDeactivate: build.mutation<
      RequestStatusesDeactivateApiResponse,
      RequestStatusesDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/sub-statuses/${queryArg.subStatusId}/deactivate`,
        method: "POST",
      }),
    }),
    requestStatusesSaveSetting: build.mutation<
      RequestStatusesSaveSettingApiResponse,
      RequestStatusesSaveSettingApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-statuses/${queryArg.status}`,
        method: "PUT",
        body: queryArg.requestStatusSettingRequest,
      }),
    }),
    requestTemplatesList: build.query<
      RequestTemplatesListApiResponse,
      RequestTemplatesListApiArg
    >({
      query: () => ({ url: `/api/v1/request-templates` }),
    }),
    requestTemplatesCreate: build.mutation<
      RequestTemplatesCreateApiResponse,
      RequestTemplatesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-templates`,
        method: "POST",
        body: queryArg.createRequestTemplateRequest,
      }),
    }),
    requestTemplatesDelete: build.mutation<
      RequestTemplatesDeleteApiResponse,
      RequestTemplatesDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/request-templates/${queryArg.templateId}`,
        method: "DELETE",
      }),
    }),
    crossSiteRequestsList: build.query<
      CrossSiteRequestsListApiResponse,
      CrossSiteRequestsListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/requests`,
        params: {
          siteId: queryArg.siteId,
          view: queryArg.view,
          mine: queryArg.mine,
          status: queryArg.status,
          priority: queryArg.priority,
          zoneId: queryArg.zoneId,
          productId: queryArg.productId,
          supplierId: queryArg.supplierId,
          from: queryArg["from"],
          to: queryArg.to,
          q: queryArg.q,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    rolesList: build.query<RolesListApiResponse, RolesListApiArg>({
      query: () => ({ url: `/api/v1/roles` }),
    }),
    rolesCreate: build.mutation<RolesCreateApiResponse, RolesCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/roles`,
        method: "POST",
        body: queryArg.createRoleRequest,
      }),
    }),
    rolesPermissions: build.query<
      RolesPermissionsApiResponse,
      RolesPermissionsApiArg
    >({
      query: () => ({ url: `/api/v1/roles/permissions` }),
    }),
    rolesUpdate: build.mutation<RolesUpdateApiResponse, RolesUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/roles/${queryArg.roleId}`,
        method: "PUT",
        body: queryArg.updateRoleRequest,
      }),
    }),
    roomTypesList: build.query<RoomTypesListApiResponse, RoomTypesListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/room-types`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    roomTypesCreate: build.mutation<
      RoomTypesCreateApiResponse,
      RoomTypesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/room-types`,
        method: "POST",
        body: queryArg.createRoomTypeRequest,
      }),
    }),
    roomTypesDelete: build.mutation<
      RoomTypesDeleteApiResponse,
      RoomTypesDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/room-types/${queryArg.roomTypeId}`,
        method: "DELETE",
      }),
    }),
    roomTypesUpdate: build.mutation<
      RoomTypesUpdateApiResponse,
      RoomTypesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/room-types/${queryArg.roomTypeId}`,
        method: "PUT",
        body: queryArg.updateRoomTypeRequest,
      }),
    }),
    roomTypesActivate: build.mutation<
      RoomTypesActivateApiResponse,
      RoomTypesActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/room-types/${queryArg.roomTypeId}/activate`,
        method: "POST",
      }),
    }),
    roomTypesDeactivate: build.mutation<
      RoomTypesDeactivateApiResponse,
      RoomTypesDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/room-types/${queryArg.roomTypeId}/deactivate`,
        method: "POST",
      }),
    }),
    cashSettingsGet: build.query<
      CashSettingsGetApiResponse,
      CashSettingsGetApiArg
    >({
      query: () => ({ url: `/api/v1/settings/cash` }),
    }),
    materialSettingsGet: build.query<
      MaterialSettingsGetApiResponse,
      MaterialSettingsGetApiArg
    >({
      query: () => ({ url: `/api/v1/settings/materials` }),
    }),
    siteTypesList: build.query<SiteTypesListApiResponse, SiteTypesListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/site-types`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    siteTypesCreate: build.mutation<
      SiteTypesCreateApiResponse,
      SiteTypesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/site-types`,
        method: "POST",
        body: queryArg.createSiteTypeRequest,
      }),
    }),
    siteTypesDelete: build.mutation<
      SiteTypesDeleteApiResponse,
      SiteTypesDeleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/site-types/${queryArg.siteTypeId}`,
        method: "DELETE",
      }),
    }),
    siteTypesUpdate: build.mutation<
      SiteTypesUpdateApiResponse,
      SiteTypesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/site-types/${queryArg.siteTypeId}`,
        method: "PUT",
        body: queryArg.updateSiteTypeRequest,
      }),
    }),
    siteTypesActivate: build.mutation<
      SiteTypesActivateApiResponse,
      SiteTypesActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/site-types/${queryArg.siteTypeId}/activate`,
        method: "POST",
      }),
    }),
    siteTypesDeactivate: build.mutation<
      SiteTypesDeactivateApiResponse,
      SiteTypesDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/site-types/${queryArg.siteTypeId}/deactivate`,
        method: "POST",
      }),
    }),
    sitesList: build.query<SitesListApiResponse, SitesListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites`,
        params: {
          q: queryArg.q,
          type: queryArg["type"],
          wilaya: queryArg.wilaya,
          includeArchived: queryArg.includeArchived,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    sitesCreate: build.mutation<SitesCreateApiResponse, SitesCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites`,
        method: "POST",
        body: queryArg.createSiteRequest,
      }),
    }),
    sitesSuggestCode: build.query<
      SitesSuggestCodeApiResponse,
      SitesSuggestCodeApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/code-suggestion`,
        params: {
          type: queryArg["type"],
          name: queryArg.name,
        },
      }),
    }),
    sitesGet: build.query<SitesGetApiResponse, SitesGetApiArg>({
      query: (queryArg) => ({ url: `/api/v1/sites/${queryArg.siteId}` }),
    }),
    sitesUpdate: build.mutation<SitesUpdateApiResponse, SitesUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}`,
        method: "PUT",
        body: queryArg.updateSiteRequest,
      }),
    }),
    sitesArchive: build.mutation<SitesArchiveApiResponse, SitesArchiveApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/archive`,
        method: "POST",
      }),
    }),
    deliveriesList: build.query<
      DeliveriesListApiResponse,
      DeliveriesListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries`,
        params: {
          requestId: queryArg.requestId,
          unattached: queryArg.unattached,
          withReserve: queryArg.withReserve,
          missingNote: queryArg.missingNote,
          status: queryArg.status,
          supplierId: queryArg.supplierId,
          productId: queryArg.productId,
          q: queryArg.q,
          from: queryArg["from"],
          to: queryArg.to,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    deliveriesCreate: build.mutation<
      DeliveriesCreateApiResponse,
      DeliveriesCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries`,
        method: "POST",
        body: queryArg.createDeliveryRequest,
      }),
    }),
    deliveriesGet: build.query<DeliveriesGetApiResponse, DeliveriesGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries/${queryArg.deliveryId}`,
      }),
    }),
    deliveriesUpdate: build.mutation<
      DeliveriesUpdateApiResponse,
      DeliveriesUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries/${queryArg.deliveryId}`,
        method: "PUT",
        body: queryArg.updateDeliveryRequest,
      }),
    }),
    deliveriesAttach: build.mutation<
      DeliveriesAttachApiResponse,
      DeliveriesAttachApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries/${queryArg.deliveryId}/attach`,
        method: "POST",
        body: queryArg.attachBody,
      }),
    }),
    deliveriesCancel: build.mutation<
      DeliveriesCancelApiResponse,
      DeliveriesCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries/${queryArg.deliveryId}/cancel`,
        method: "POST",
        body: queryArg.reasonBody,
      }),
    }),
    photosCreate: build.mutation<PhotosCreateApiResponse, PhotosCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/deliveries/${queryArg.deliveryId}/photos`,
        method: "POST",
        body: queryArg.createPhotoRequest,
      }),
    }),
    followUpGet: build.query<FollowUpGetApiResponse, FollowUpGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/follow-up`,
      }),
    }),
    siteMembersList: build.query<
      SiteMembersListApiResponse,
      SiteMembersListApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/members`,
      }),
    }),
    siteMembersRemove: build.mutation<
      SiteMembersRemoveApiResponse,
      SiteMembersRemoveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/members/${queryArg.userId}`,
        method: "DELETE",
      }),
    }),
    siteMembersAssign: build.mutation<
      SiteMembersAssignApiResponse,
      SiteMembersAssignApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/members/${queryArg.userId}`,
        method: "PUT",
      }),
    }),
    photosDownload: build.query<
      PhotosDownloadApiResponse,
      PhotosDownloadApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/photos/${queryArg.photoId}/content`,
      }),
    }),
    photosUpload: build.mutation<PhotosUploadApiResponse, PhotosUploadApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/photos/${queryArg.photoId}/content`,
        method: "PUT",
        body: queryArg.body,
      }),
    }),
    purchaseOrdersCreate: build.mutation<
      PurchaseOrdersCreateApiResponse,
      PurchaseOrdersCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/purchase-orders`,
        method: "POST",
        body: queryArg.createPurchaseOrderRequest,
      }),
    }),
    purchaseOrdersGet: build.query<
      PurchaseOrdersGetApiResponse,
      PurchaseOrdersGetApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/purchase-orders/${queryArg.purchaseOrderId}`,
      }),
    }),
    requestGroupsCreate: build.mutation<
      RequestGroupsCreateApiResponse,
      RequestGroupsCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/request-groups`,
        method: "POST",
        body: queryArg.createRequestGroupRequest,
      }),
    }),
    requestsList: build.query<RequestsListApiResponse, RequestsListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests`,
        params: {
          view: queryArg.view,
          mine: queryArg.mine,
          status: queryArg.status,
          priority: queryArg.priority,
          zoneId: queryArg.zoneId,
          productId: queryArg.productId,
          supplierId: queryArg.supplierId,
          from: queryArg["from"],
          to: queryArg.to,
          q: queryArg.q,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    requestsCreate: build.mutation<
      RequestsCreateApiResponse,
      RequestsCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests`,
        method: "POST",
        body: queryArg.createRequestRequest,
      }),
    }),
    requestsApproveBatch: build.mutation<
      RequestsApproveBatchApiResponse,
      RequestsApproveBatchApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/batch/approve`,
        method: "POST",
        body: queryArg.requestIdsBody,
      }),
    }),
    requestsArchiveBatch: build.mutation<
      RequestsArchiveBatchApiResponse,
      RequestsArchiveBatchApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/batch/archive`,
        method: "POST",
        body: queryArg.requestIdsBody,
      }),
    }),
    requestsGet: build.query<RequestsGetApiResponse, RequestsGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}`,
      }),
    }),
    requestsUpdate: build.mutation<
      RequestsUpdateApiResponse,
      RequestsUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}`,
        method: "PUT",
        body: queryArg.updateRequestRequest,
      }),
    }),
    requestsApprove: build.mutation<
      RequestsApproveApiResponse,
      RequestsApproveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/approve`,
        method: "POST",
        body: queryArg.approveBody,
      }),
    }),
    requestsArchive: build.mutation<
      RequestsArchiveApiResponse,
      RequestsArchiveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/archive`,
        method: "POST",
      }),
    }),
    requestsCancel: build.mutation<
      RequestsCancelApiResponse,
      RequestsCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/cancel`,
        method: "POST",
        body: queryArg.reasonBody,
      }),
    }),
    requestsLinkProduct: build.mutation<
      RequestsLinkProductApiResponse,
      RequestsLinkProductApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/link-product`,
        method: "POST",
        body: queryArg.linkProductBody,
      }),
    }),
    ordersCreate: build.mutation<OrdersCreateApiResponse, OrdersCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/order`,
        method: "POST",
        body: queryArg.createOrderRequest,
      }),
    }),
    ordersUpdate: build.mutation<OrdersUpdateApiResponse, OrdersUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/order`,
        method: "PUT",
        body: queryArg.updateOrderRequest,
      }),
    }),
    ordersCancel: build.mutation<OrdersCancelApiResponse, OrdersCancelApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/order/cancel`,
        method: "POST",
        body: queryArg.reasonBody,
      }),
    }),
    requestsReceive: build.mutation<
      RequestsReceiveApiResponse,
      RequestsReceiveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/receive`,
        method: "POST",
        body: queryArg.receiveBody,
      }),
    }),
    requestsReject: build.mutation<
      RequestsRejectApiResponse,
      RequestsRejectApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/reject`,
        method: "POST",
        body: queryArg.reasonBody,
      }),
    }),
    requestsRestore: build.mutation<
      RequestsRestoreApiResponse,
      RequestsRestoreApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/restore`,
        method: "POST",
      }),
    }),
    requestsSettle: build.mutation<
      RequestsSettleApiResponse,
      RequestsSettleApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/settle`,
        method: "POST",
        body: queryArg.reasonBody,
      }),
    }),
    requestsSetSubStatus: build.mutation<
      RequestsSetSubStatusApiResponse,
      RequestsSetSubStatusApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/requests/${queryArg.requestId}/sub-status`,
        method: "POST",
        body: queryArg.setSubStatusBody,
      }),
    }),
    sitesRestore: build.mutation<SitesRestoreApiResponse, SitesRestoreApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/restore`,
        method: "POST",
      }),
    }),
    workTasksList: build.query<WorkTasksListApiResponse, WorkTasksListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks`,
        params: {
          zoneId: queryArg.zoneId,
          tierId: queryArg.tierId,
          taskStatus: queryArg.taskStatus,
          month: queryArg.month,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    workTasksCreate: build.mutation<
      WorkTasksCreateApiResponse,
      WorkTasksCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks`,
        method: "POST",
        body: queryArg.createWorkTasksRequest,
      }),
    }),
    workTasksUpdate: build.mutation<
      WorkTasksUpdateApiResponse,
      WorkTasksUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}`,
        method: "PUT",
        body: queryArg.updateWorkTaskRequest,
      }),
    }),
    workTasksAccept: build.mutation<
      WorkTasksAcceptApiResponse,
      WorkTasksAcceptApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}/accept`,
        method: "POST",
      }),
    }),
    workTasksCancel: build.mutation<
      WorkTasksCancelApiResponse,
      WorkTasksCancelApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}/cancel`,
        method: "POST",
        body: queryArg.cancelTaskBody,
      }),
    }),
    workTasksComplete: build.mutation<
      WorkTasksCompleteApiResponse,
      WorkTasksCompleteApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}/complete`,
        method: "POST",
        body: queryArg.completeTaskBody,
      }),
    }),
    workTasksProgress: build.mutation<
      WorkTasksProgressApiResponse,
      WorkTasksProgressApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}/progress`,
        method: "POST",
        body: queryArg.taskProgressBody,
      }),
    }),
    workTasksStart: build.mutation<
      WorkTasksStartApiResponse,
      WorkTasksStartApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tasks/${queryArg.taskId}/start`,
        method: "POST",
      }),
    }),
    siteTiersList: build.query<SiteTiersListApiResponse, SiteTiersListApiArg>({
      query: (queryArg) => ({ url: `/api/v1/sites/${queryArg.siteId}/tiers` }),
    }),
    siteTiersRemove: build.mutation<
      SiteTiersRemoveApiResponse,
      SiteTiersRemoveApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tiers/${queryArg.tierId}`,
        method: "DELETE",
      }),
    }),
    siteTiersAssign: build.mutation<
      SiteTiersAssignApiResponse,
      SiteTiersAssignApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/tiers/${queryArg.tierId}`,
        method: "PUT",
      }),
    }),
    workTasksReport: build.query<
      WorkTasksReportApiResponse,
      WorkTasksReportApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/work-report`,
        params: {
          month: queryArg.month,
        },
      }),
    }),
    workTasksZoneWorkers: build.query<
      WorkTasksZoneWorkersApiResponse,
      WorkTasksZoneWorkersApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zone-workers`,
      }),
    }),
    zonesList: build.query<ZonesListApiResponse, ZonesListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones`,
        params: {
          block: queryArg.block,
          q: queryArg.q,
          includeArchived: queryArg.includeArchived,
          pageSize: queryArg.pageSize,
          cursor: queryArg.cursor,
        },
      }),
    }),
    zonesCreate: build.mutation<ZonesCreateApiResponse, ZonesCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones`,
        method: "POST",
        body: queryArg.createZoneRequest,
      }),
    }),
    zonesCreateStructure: build.mutation<
      ZonesCreateStructureApiResponse,
      ZonesCreateStructureApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/structure`,
        method: "POST",
        body: queryArg.createZoneStructureRequest,
      }),
    }),
    zonesDelete: build.mutation<ZonesDeleteApiResponse, ZonesDeleteApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}`,
        method: "DELETE",
      }),
    }),
    zonesGet: build.query<ZonesGetApiResponse, ZonesGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}`,
      }),
    }),
    zonesUpdate: build.mutation<ZonesUpdateApiResponse, ZonesUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}`,
        method: "PUT",
        body: queryArg.updateZoneRequest,
      }),
    }),
    zonesArchive: build.mutation<ZonesArchiveApiResponse, ZonesArchiveApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}/archive`,
        method: "POST",
      }),
    }),
    zonesDuplicate: build.mutation<
      ZonesDuplicateApiResponse,
      ZonesDuplicateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}/duplicate`,
        method: "POST",
        body: queryArg.duplicateZoneRequest,
      }),
    }),
    zonesRestore: build.mutation<ZonesRestoreApiResponse, ZonesRestoreApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sites/${queryArg.siteId}/zones/${queryArg.zoneId}/restore`,
        method: "POST",
      }),
    }),
    suppliersList: build.query<SuppliersListApiResponse, SuppliersListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/suppliers`,
        params: {
          q: queryArg.q,
          isActive: queryArg.isActive,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    suppliersCreate: build.mutation<
      SuppliersCreateApiResponse,
      SuppliersCreateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/suppliers`,
        method: "POST",
        body: queryArg.createSupplierRequest,
      }),
    }),
    suppliersGet: build.query<SuppliersGetApiResponse, SuppliersGetApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/suppliers/${queryArg.supplierId}`,
      }),
    }),
    suppliersUpdate: build.mutation<
      SuppliersUpdateApiResponse,
      SuppliersUpdateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/suppliers/${queryArg.supplierId}`,
        method: "PUT",
        body: queryArg.updateSupplierRequest,
      }),
    }),
    suppliersActivate: build.mutation<
      SuppliersActivateApiResponse,
      SuppliersActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/suppliers/${queryArg.supplierId}/activate`,
        method: "POST",
      }),
    }),
    suppliersDeactivate: build.mutation<
      SuppliersDeactivateApiResponse,
      SuppliersDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/suppliers/${queryArg.supplierId}/deactivate`,
        method: "POST",
      }),
    }),
    syncChanges: build.query<SyncChangesApiResponse, SyncChangesApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sync/changes`,
        params: {
          since: queryArg.since,
          siteId: queryArg.siteId,
          limit: queryArg.limit,
        },
      }),
    }),
    syncPush: build.mutation<SyncPushApiResponse, SyncPushApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/sync/push`,
        method: "POST",
        body: queryArg.syncPushRequest,
      }),
    }),
    tiersList: build.query<TiersListApiResponse, TiersListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/tiers`,
        params: {
          q: queryArg.q,
          tradeId: queryArg.tradeId,
          isActive: queryArg.isActive,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    tiersCreate: build.mutation<TiersCreateApiResponse, TiersCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/tiers`,
        method: "POST",
        body: queryArg.createTierRequest,
      }),
    }),
    tiersGet: build.query<TiersGetApiResponse, TiersGetApiArg>({
      query: (queryArg) => ({ url: `/api/v1/tiers/${queryArg.tierId}` }),
    }),
    tiersUpdate: build.mutation<TiersUpdateApiResponse, TiersUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/tiers/${queryArg.tierId}`,
        method: "PUT",
        body: queryArg.updateTierRequest,
      }),
    }),
    tiersActivate: build.mutation<
      TiersActivateApiResponse,
      TiersActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/tiers/${queryArg.tierId}/activate`,
        method: "POST",
      }),
    }),
    tiersDeactivate: build.mutation<
      TiersDeactivateApiResponse,
      TiersDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/tiers/${queryArg.tierId}/deactivate`,
        method: "POST",
      }),
    }),
    tradesList: build.query<TradesListApiResponse, TradesListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/trades`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    tradesCreate: build.mutation<TradesCreateApiResponse, TradesCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/trades`,
        method: "POST",
        body: queryArg.createTradeRequest,
      }),
    }),
    tradesUpdate: build.mutation<TradesUpdateApiResponse, TradesUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/trades/${queryArg.tradeId}`,
        method: "PUT",
        body: queryArg.updateTradeRequest,
      }),
    }),
    tradesActivate: build.mutation<
      TradesActivateApiResponse,
      TradesActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/trades/${queryArg.tradeId}/activate`,
        method: "POST",
      }),
    }),
    tradesDeactivate: build.mutation<
      TradesDeactivateApiResponse,
      TradesDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/trades/${queryArg.tradeId}/deactivate`,
        method: "POST",
      }),
    }),
    unitsList: build.query<UnitsListApiResponse, UnitsListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/units`,
        params: {
          includeInactive: queryArg.includeInactive,
        },
      }),
    }),
    unitsUpdate: build.mutation<UnitsUpdateApiResponse, UnitsUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/units/${queryArg.unitId}`,
        method: "PUT",
        body: queryArg.updateUnitRequest,
      }),
    }),
    unitsActivate: build.mutation<
      UnitsActivateApiResponse,
      UnitsActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/units/${queryArg.unitId}/activate`,
        method: "POST",
      }),
    }),
    unitsDeactivate: build.mutation<
      UnitsDeactivateApiResponse,
      UnitsDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/units/${queryArg.unitId}/deactivate`,
        method: "POST",
      }),
    }),
    usersList: build.query<UsersListApiResponse, UsersListApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/users`,
        params: {
          q: queryArg.q,
          roleName: queryArg.roleName,
          isActive: queryArg.isActive,
          sort: queryArg.sort,
          page: queryArg.page,
          pageSize: queryArg.pageSize,
        },
      }),
    }),
    usersCreate: build.mutation<UsersCreateApiResponse, UsersCreateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/users`,
        method: "POST",
        body: queryArg.createUserRequest,
      }),
    }),
    usersGet: build.query<UsersGetApiResponse, UsersGetApiArg>({
      query: (queryArg) => ({ url: `/api/v1/users/${queryArg.userId}` }),
    }),
    usersUpdate: build.mutation<UsersUpdateApiResponse, UsersUpdateApiArg>({
      query: (queryArg) => ({
        url: `/api/v1/users/${queryArg.userId}`,
        method: "PUT",
        body: queryArg.updateUserRequest,
      }),
    }),
    usersActivate: build.mutation<
      UsersActivateApiResponse,
      UsersActivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/users/${queryArg.userId}/activate`,
        method: "POST",
      }),
    }),
    usersDeactivate: build.mutation<
      UsersDeactivateApiResponse,
      UsersDeactivateApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/users/${queryArg.userId}/deactivate`,
        method: "POST",
      }),
    }),
    usersResetPassword: build.mutation<
      UsersResetPasswordApiResponse,
      UsersResetPasswordApiArg
    >({
      query: (queryArg) => ({
        url: `/api/v1/users/${queryArg.userId}/reset-password`,
        method: "POST",
      }),
    }),
  }),
  overrideExisting: false,
});
export { injectedRtkApi as chantierApi };
export type AttendanceMonthApiResponse =
  /** status 200 OK */ AttendanceMonthResponse;
export type AttendanceMonthApiArg = {
  /** Mois (`AAAA-MM`). */
  month?: string;
  /** Ouvriers ou utilisateurs seulement ; absent : tout le monde. */
  kind?: PayrollPersonKind;
};
export type AttendanceDeleteApiResponse = unknown;
export type AttendanceDeleteApiArg = {
  tierId: string;
  date: string;
};
export type AttendanceSetApiResponse =
  /** status 200 OK */ AttendanceMarkResponse;
export type AttendanceSetApiArg = {
  tierId: string;
  date: string;
  setAttendanceRequest: SetAttendanceRequest;
};
export type AuthChangePasswordApiResponse = unknown;
export type AuthChangePasswordApiArg = {
  changePasswordRequest: ChangePasswordRequest;
};
export type AuthLoginApiResponse = /** status 200 OK */ AuthResult;
export type AuthLoginApiArg = {
  loginRequest: LoginRequest;
};
export type AuthLogoutApiResponse = unknown;
export type AuthLogoutApiArg = {
  logoutRequest: LogoutRequest;
};
export type AuthMeApiResponse = /** status 200 OK */ MeResponse;
export type AuthMeApiArg = void;
export type AuthUpdateLanguageApiResponse = unknown;
export type AuthUpdateLanguageApiArg = {
  updateLanguageRequest: UpdateLanguageRequest;
};
export type AuthRefreshApiResponse = /** status 200 OK */ AuthResult;
export type AuthRefreshApiArg = {
  refreshRequest: RefreshRequest;
};
export type CashAdvancesForCashApiResponse =
  /** status 200 OK */ CashAdvancesResponse;
export type CashAdvancesForCashApiArg = {
  /** Mois `AAAA-MM`, obligatoire. */
  month?: string;
  /** Un chantier. */
  siteId?: string;
  /** Les caisses d'un chef. */
  holderUserId?: string;
  /** Une personne. */
  tierId?: string;
  /** Recherche dans le nom. */
  q?: string;
};
export type CashBoxesOpenApiResponse =
  | /** status 200 OK */ CashBoxDetailResponse
  | /** status 201 Created */ CashBoxDetailResponse;
export type CashBoxesOpenApiArg = {
  openCashBoxRequest: OpenCashBoxRequest;
};
export type CashBoxesEligibleHoldersApiResponse =
  /** status 200 OK */ CashEligibleHoldersResponse;
export type CashBoxesEligibleHoldersApiArg = void;
export type CashBoxesFiltersApiResponse =
  /** status 200 OK */ CashFiltersResponse;
export type CashBoxesFiltersApiArg = void;
export type CashBoxesMineApiResponse = /** status 200 OK */ CashMineResponse;
export type CashBoxesMineApiArg = {
  /** Ajouter les caisses clôturées. */
  includeClosed?: boolean;
};
export type CashBoxesGetApiResponse =
  /** status 200 OK */ CashBoxDetailResponse;
export type CashBoxesGetApiArg = {
  boxId: string;
};
export type CashBoxesCloseApiResponse = /** status 200 OK */ CashBoxResponse;
export type CashBoxesCloseApiArg = {
  boxId: string;
};
export type CashExpensesCreateApiResponse =
  | /** status 200 OK */ CashExpenseResult
  | /** status 201 Created */ CashExpenseResult;
export type CashExpensesCreateApiArg = {
  boxId: string;
  createCashExpenseRequest: CreateCashExpenseRequest;
};
export type CashExpensesGetApiResponse =
  /** status 200 OK */ CashExpenseDetailResponse;
export type CashExpensesGetApiArg = {
  boxId: string;
  expenseId: string;
};
export type CashExpensesUpdateApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashExpensesUpdateApiArg = {
  boxId: string;
  expenseId: string;
  updateCashExpenseRequest: UpdateCashExpenseRequest;
};
export type CashControlApproveApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashControlApproveApiArg = {
  boxId: string;
  expenseId: string;
  approveCashExpenseBody: ApproveCashExpenseBody;
};
export type CashExpensesCancelApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashExpensesCancelApiArg = {
  boxId: string;
  expenseId: string;
  cancelCashExpenseBody: CancelCashExpenseBody;
};
export type CashExpensesMoveApiResponse =
  | /** status 200 OK */ CashExpenseResult
  | /** status 201 Created */ CashExpenseResult;
export type CashExpensesMoveApiArg = {
  boxId: string;
  expenseId: string;
  moveCashExpenseRequest: MoveCashExpenseRequest;
};
export type CashPhotosCreateApiResponse =
  | /** status 200 OK */ CashPhotoResponse
  | /** status 201 Created */ CashPhotoResponse;
export type CashPhotosCreateApiArg = {
  boxId: string;
  expenseId: string;
  createPhotoRequest: CreatePhotoRequest;
};
export type CashPhotosDeleteApiResponse = unknown;
export type CashPhotosDeleteApiArg = {
  boxId: string;
  expenseId: string;
  photoId: string;
};
export type CashControlRejectApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashControlRejectApiArg = {
  boxId: string;
  expenseId: string;
  reviewCashExpenseBody: ReviewCashExpenseBody;
};
export type CashControlRequestInfoApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashControlRequestInfoApiArg = {
  boxId: string;
  expenseId: string;
  reviewCashExpenseBody: ReviewCashExpenseBody;
};
export type CashExpensesResubmitApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashExpensesResubmitApiArg = {
  boxId: string;
  expenseId: string;
  resubmitCashExpenseBody: ResubmitCashExpenseBody;
};
export type CashControlUndoReviewApiResponse =
  /** status 200 OK */ CashExpenseResult;
export type CashControlUndoReviewApiArg = {
  boxId: string;
  expenseId: string;
  reviewCashExpenseBody: ReviewCashExpenseBody;
};
export type CashFundingsCreateApiResponse =
  | /** status 200 OK */ CashTransferResult
  | /** status 201 Created */ CashTransferResult;
export type CashFundingsCreateApiArg = {
  boxId: string;
  createCashFundingRequest: CreateCashFundingRequest;
};
export type CashFundingsCancelApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashFundingsCancelApiArg = {
  boxId: string;
  fundingId: string;
  cancelCashFundingBody: CancelCashFundingBody;
};
export type CashFundingsConfirmApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashFundingsConfirmApiArg = {
  boxId: string;
  fundingId: string;
};
export type CashFundingsDisputeApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashFundingsDisputeApiArg = {
  boxId: string;
  fundingId: string;
  disputeCashFundingBody: DisputeCashFundingBody;
};
export type CashBoxesLedgerApiResponse =
  /** status 200 OK */ PagedResultOfCashLedgerLine;
export type CashBoxesLedgerApiArg = {
  /** Caisse. */
  boxId: string;
  /** Mois (`AAAA-MM`). */
  month?: string;
  /** Date d'opération à partir de (incluse). */
  from?: null | string;
  /** Date d'opération jusqu'à (incluse). */
  to?: null | string;
  /** `Funding`, `Return` ou `Expense`. */
  kind?: CashLedgerKind;
  /** Dépenses d'une catégorie. */
  categoryId?: string;
  /** Statut d'un transfert ou d'une dépense (`Submitted`, `Confirmed`, `Cancelled`...). */
  status?: string;
  /** `true` : seulement les dépenses sans reçu (motif et aucune photo reçue). */
  noProof?: boolean;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type CashReturnsCreateApiResponse =
  | /** status 200 OK */ CashTransferResult
  | /** status 201 Created */ CashTransferResult;
export type CashReturnsCreateApiArg = {
  boxId: string;
  createCashReturnRequest: CreateCashReturnRequest;
};
export type CashReturnsCreateObservedApiResponse =
  | /** status 200 OK */ CashTransferResult
  | /** status 201 Created */ CashTransferResult;
export type CashReturnsCreateObservedApiArg = {
  boxId: string;
  observedCashReturnRequest: ObservedCashReturnRequest;
};
export type CashReturnsCancelApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashReturnsCancelApiArg = {
  boxId: string;
  returnId: string;
  cashReturnReasonBody: CashReturnReasonBody;
};
export type CashReturnsConfirmApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashReturnsConfirmApiArg = {
  boxId: string;
  returnId: string;
};
export type CashReturnsDisputeApiResponse =
  /** status 200 OK */ CashTransferResult;
export type CashReturnsDisputeApiArg = {
  boxId: string;
  returnId: string;
  cashReturnReasonBody: CashReturnReasonBody;
};
export type CashBoxesSetThresholdApiResponse =
  /** status 200 OK */ CashBoxResponse;
export type CashBoxesSetThresholdApiArg = {
  boxId: string;
  updateCashThresholdRequest: UpdateCashThresholdRequest;
};
export type CashCategoriesListApiResponse =
  /** status 200 OK */ ItemsResponseOfCashCategoryResponse;
export type CashCategoriesListApiArg = {
  /** Ajouter les catégories désactivées. */
  includeInactive?: boolean;
};
export type CashCategoriesCreateApiResponse =
  /** status 201 Created */ CashCategoryResponse;
export type CashCategoriesCreateApiArg = {
  createCashCategoryRequest: CreateCashCategoryRequest;
};
export type CashCategoriesUpdateApiResponse =
  /** status 200 OK */ CashCategoryResponse;
export type CashCategoriesUpdateApiArg = {
  categoryId: string;
  updateCashCategoryRequest: UpdateCashCategoryRequest;
};
export type CashCategoriesActivateApiResponse =
  /** status 200 OK */ CashCategoryResponse;
export type CashCategoriesActivateApiArg = {
  categoryId: string;
};
export type CashCategoriesDeactivateApiResponse =
  /** status 200 OK */ CashCategoryResponse;
export type CashCategoriesDeactivateApiArg = {
  categoryId: string;
};
export type CashControlListApiResponse =
  /** status 200 OK */ PagedResultOfCashExpenseResponse;
export type CashControlListApiArg = {
  /** `Submitted` (défaut), `NeedsInfo`, `Approved`, `Rejected` ou `Cancelled`. */
  status?: string;
  /** Dépenses d'un chef. */
  holderUserId?: string;
  /** Dépenses d'un chantier. */
  siteId?: string;
  /** Dépenses d'une catégorie. */
  categoryId?: string;
  /** Date de dépense à partir de. */
  from?: null | string;
  /** Date de dépense jusqu'à. */
  to?: null | string;
  /** `date` (défaut), `-date` ou `-amount`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type CashControlApproveBatchApiResponse =
  /** status 200 OK */ CashBatchResponse;
export type CashControlApproveBatchApiArg = {
  approveCashExpensesRequest: ApproveCashExpensesRequest;
};
export type CashExpenseChecksCheckApiResponse =
  /** status 200 OK */ CashDuplicateCheckResponse;
export type CashExpenseChecksCheckApiArg = {
  /** Date de la dépense (obligatoire). */
  date?: null | string;
  /** Montant ; sans lui ou sans `categoryId`, `duplicates` est vide. */
  amount?: number;
  /** Catégorie. */
  categoryId?: string;
  /** Personne payée : ajoute `advancesThisMonth`. */
  tierId?: string;
  /** Bénéficiaire saisi librement. */
  beneficiaryName?: string;
  /** Dépense en cours de correction, à ignorer. */
  excludeExpenseId?: string;
};
export type CashHoldersListApiResponse =
  /** status 200 OK */ CashHoldersResponse;
export type CashHoldersListApiArg = {
  /** Caisses d'un chantier. */
  siteId?: string;
  /** Ajouter les caisses clôturées. */
  includeClosed?: boolean;
  /** `holderName` (défaut) ou `-balance`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type CashPhotosDownloadApiResponse =
  /** status 200 Le fichier JPEG (métadonnées EXIF retirées). */ Blob;
export type CashPhotosDownloadApiArg = {
  photoId: string;
};
export type CashPhotosUploadApiResponse =
  /** status 200 OK */ CashPhotoResponse;
export type CashPhotosUploadApiArg = {
  photoId: string;
  /** Le fichier JPEG lui-même (5 Mo au plus) ; `Content-Type: image/jpeg`. */
  body: Blob;
};
export type OrderSuggestionsPricesApiResponse =
  /** status 200 OK */ OrderPreviewResponse;
export type OrderSuggestionsPricesApiArg = {
  orderPreviewRequest: OrderPreviewRequest;
};
export type OrderSuggestionsLastSuppliersApiResponse =
  /** status 200 OK */ LastSupplierResponse[];
export type OrderSuggestionsLastSuppliersApiArg = {
  /** Produits du catalogue (50 au plus), paramètre répété. */
  productId?: string[];
};
export type PayrollMonthApiResponse = /** status 200 OK */ PayrollMonthResponse;
export type PayrollMonthApiArg = {
  /** Mois (`AAAA-MM`). */
  month?: string;
  /** Ouvriers ou utilisateurs seulement ; absent : tout le monde. */
  kind?: PayrollPersonKind;
};
export type PayrollBonusApiResponse = /** status 200 OK */ PayrollBonusResponse;
export type PayrollBonusApiArg = {
  payrollBonusRequest: PayrollBonusRequest;
};
export type CashAdvancesForPayrollApiResponse =
  /** status 200 OK */ CashAdvancesResponse;
export type CashAdvancesForPayrollApiArg = {
  /** Mois `AAAA-MM`, obligatoire. */
  month?: string;
  /** Un chantier. */
  siteId?: string;
  /** Les caisses d'un chef. */
  holderUserId?: string;
  /** Une personne. */
  tierId?: string;
  /** Recherche dans le nom. */
  q?: string;
};
export type PayrollExportApiResponse =
  /** status 200 Le classeur Excel (.xlsx). */ Blob;
export type PayrollExportApiArg = {
  /** Mois (`AAAA-MM`). */
  month?: string;
  /** Ouvriers ou utilisateurs seulement ; absent : tout le monde. */
  kind?: PayrollPersonKind;
};
export type PayrollGenerateApiResponse =
  /** status 200 OK */ PayrollGenerationResponse;
export type PayrollGenerateApiArg = {
  generatePayrollRequest: GeneratePayrollRequest;
};
export type PayrollCreateApiResponse = /** status 200 OK */ PayslipResponse;
export type PayrollCreateApiArg = {
  createPayslipRequest: CreatePayslipRequest;
};
export type PayrollDeleteApiResponse = unknown;
export type PayrollDeleteApiArg = {
  payslipId: string;
};
export type PayrollGetApiResponse = /** status 200 OK */ PayslipResponse;
export type PayrollGetApiArg = {
  payslipId: string;
};
export type PayrollUpdateApiResponse = /** status 200 OK */ PayslipResponse;
export type PayrollUpdateApiArg = {
  payslipId: string;
  updatePayslipRequest: UpdatePayslipRequest;
};
export type PayrollPayApiResponse = /** status 200 OK */ PayslipResponse;
export type PayrollPayApiArg = {
  payslipId: string;
  payPayslipRequest: PayPayslipRequest;
};
export type UnitRatesListApiResponse =
  /** status 200 OK */ ItemsResponseOfUnitRateResponse;
export type UnitRatesListApiArg = void;
export type UnitRatesCreateApiResponse =
  /** status 201 Created */ UnitRateResponse;
export type UnitRatesCreateApiArg = {
  createUnitRateRequest: CreateUnitRateRequest;
};
export type UnitRatesDeleteApiResponse = unknown;
export type UnitRatesDeleteApiArg = {
  unitRateId: string;
};
export type UnitRatesUpdateApiResponse = /** status 200 OK */ UnitRateResponse;
export type UnitRatesUpdateApiArg = {
  unitRateId: string;
  updateUnitRateRequest: UpdateUnitRateRequest;
};
export type PayrollGetSettingsApiResponse =
  /** status 200 OK */ TierPayResponse;
export type PayrollGetSettingsApiArg = {
  tierId: string;
};
export type PayrollSetSettingsApiResponse =
  /** status 200 OK */ TierPayResponse;
export type PayrollSetSettingsApiArg = {
  tierId: string;
  setTierPayRequest: SetTierPayRequest;
};
export type PayrollHistoryApiResponse =
  /** status 200 OK */ ItemsResponseOfPayslipResponse;
export type PayrollHistoryApiArg = {
  tierId: string;
};
export type PayrollTasksApiResponse = /** status 200 OK */ PayrollTasksResponse;
export type PayrollTasksApiArg = {
  /** Personne. */
  tierId: string;
  /** Mois (`AAAA-MM`). */
  month?: string;
};
export type ProductsListApiResponse =
  /** status 200 OK */ PagedResultOfProductResponse;
export type ProductsListApiArg = {
  /** Recherche dans le nom (français ou arabe). */
  q?: string;
  /** Limiter à une catégorie. */
  category?: ProductCategory;
  /** Limiter aux produits actifs (`true`) ou désactivés (`false`). */
  isActive?: boolean;
  /** `name` (défaut), `-name`, `category`, `-category`, `createdAt`, `-createdAt`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
  /** Limiter aux produits sans prix (`true`) ou avec prix (`false`) ; demande `Prices.View`. */
  missingPrice?: boolean;
};
export type ProductsCreateApiResponse =
  /** status 201 Created */ ProductResponse;
export type ProductsCreateApiArg = {
  createProductRequest: CreateProductRequest;
};
export type ProductsGetApiResponse = /** status 200 OK */ ProductResponse;
export type ProductsGetApiArg = {
  productId: string;
};
export type ProductsUpdateApiResponse = /** status 200 OK */ ProductResponse;
export type ProductsUpdateApiArg = {
  productId: string;
  updateProductRequest: UpdateProductRequest;
};
export type ProductsActivateApiResponse = /** status 200 OK */ ProductResponse;
export type ProductsActivateApiArg = {
  productId: string;
};
export type ProductsDeactivateApiResponse =
  /** status 200 OK */ ProductResponse;
export type ProductsDeactivateApiArg = {
  productId: string;
};
export type ReferenceWilayasApiResponse = /** status 200 OK */ WilayaResponse[];
export type ReferenceWilayasApiArg = void;
export type ReferenceCommunesApiResponse =
  /** status 200 OK */ CommuneResponse[];
export type ReferenceCommunesApiArg = {
  code: string;
};
export type RequestStatusesGetApiResponse =
  /** status 200 OK */ RequestStatusCatalogResponse;
export type RequestStatusesGetApiArg = {
  /** Inclure les sous-statuts désactivés. */
  includeInactive?: boolean;
};
export type RequestStatusesCreateApiResponse =
  /** status 201 Created */ RequestSubStatusResponse;
export type RequestStatusesCreateApiArg = {
  createSubStatusRequest: CreateSubStatusRequest;
};
export type RequestStatusesDeleteApiResponse = unknown;
export type RequestStatusesDeleteApiArg = {
  subStatusId: string;
};
export type RequestStatusesUpdateApiResponse =
  /** status 200 OK */ RequestSubStatusResponse;
export type RequestStatusesUpdateApiArg = {
  subStatusId: string;
  updateSubStatusRequest: UpdateSubStatusRequest;
};
export type RequestStatusesActivateApiResponse =
  /** status 200 OK */ RequestSubStatusResponse;
export type RequestStatusesActivateApiArg = {
  subStatusId: string;
};
export type RequestStatusesDeactivateApiResponse =
  /** status 200 OK */ RequestSubStatusResponse;
export type RequestStatusesDeactivateApiArg = {
  subStatusId: string;
};
export type RequestStatusesSaveSettingApiResponse =
  /** status 200 OK */ RequestStatusSettingResponse;
export type RequestStatusesSaveSettingApiArg = {
  status: RequestStatus;
  requestStatusSettingRequest: RequestStatusSettingRequest;
};
export type RequestTemplatesListApiResponse =
  /** status 200 OK */ RequestTemplateResponse[];
export type RequestTemplatesListApiArg = void;
export type RequestTemplatesCreateApiResponse =
  /** status 201 Created */ RequestTemplateResponse;
export type RequestTemplatesCreateApiArg = {
  createRequestTemplateRequest: CreateRequestTemplateRequest;
};
export type RequestTemplatesDeleteApiResponse = unknown;
export type RequestTemplatesDeleteApiArg = {
  templateId: string;
};
export type CrossSiteRequestsListApiResponse =
  /** status 200 OK */ PagedResultOfMaterialRequestResponse;
export type CrossSiteRequestsListApiArg = {
  /** Limiter à un chantier (404 s'il n'est pas affecté). */
  siteId?: string;
  /** `toFollow` (défaut), `toApprove`, `toOrder`, `expected`, `late` (date de besoin ou livraison prévue dépassée), `toReceive`, `received`, `closed` ou `archived`. */
  view?: string;
  /** Seulement mes demandes. */
  mine?: boolean;
  /** Limiter à un statut. */
  status?: RequestStatus;
  /** Limiter à une urgence. */
  priority?: Priority;
  /** Limiter à une zone. */
  zoneId?: string;
  /** Limiter à un produit du catalogue. */
  productId?: string;
  /** Limiter aux demandes dont la commande active est chez ce fournisseur. */
  supplierId?: string;
  /** Date de besoin à partir de (incluse). */
  from?: null | string;
  /** Date de besoin jusqu'à (incluse). */
  to?: null | string;
  /** Recherche dans le numéro, le produit et la remarque. */
  q?: string;
  /** `neededBy`, `-neededBy`, `number`, `-number`, `createdAt`, `-createdAt`, `priority`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type RolesListApiResponse =
  /** status 200 OK */ ItemsResponseOfRoleResponse;
export type RolesListApiArg = void;
export type RolesCreateApiResponse = /** status 201 Created */ RoleResponse;
export type RolesCreateApiArg = {
  createRoleRequest: CreateRoleRequest;
};
export type RolesPermissionsApiResponse =
  /** status 200 OK */ ItemsResponseOfPermissionResponse;
export type RolesPermissionsApiArg = void;
export type RolesUpdateApiResponse = /** status 200 OK */ RoleResponse;
export type RolesUpdateApiArg = {
  roleId: string;
  updateRoleRequest: UpdateRoleRequest;
};
export type RoomTypesListApiResponse =
  /** status 200 OK */ ItemsResponseOfRoomTypeResponse;
export type RoomTypesListApiArg = {
  /** Inclure les types désactivés. */
  includeInactive?: boolean;
};
export type RoomTypesCreateApiResponse =
  /** status 201 Created */ RoomTypeResponse;
export type RoomTypesCreateApiArg = {
  createRoomTypeRequest: CreateRoomTypeRequest;
};
export type RoomTypesDeleteApiResponse = unknown;
export type RoomTypesDeleteApiArg = {
  roomTypeId: string;
};
export type RoomTypesUpdateApiResponse = /** status 200 OK */ RoomTypeResponse;
export type RoomTypesUpdateApiArg = {
  roomTypeId: string;
  updateRoomTypeRequest: UpdateRoomTypeRequest;
};
export type RoomTypesActivateApiResponse =
  /** status 200 OK */ RoomTypeResponse;
export type RoomTypesActivateApiArg = {
  roomTypeId: string;
};
export type RoomTypesDeactivateApiResponse =
  /** status 200 OK */ RoomTypeResponse;
export type RoomTypesDeactivateApiArg = {
  roomTypeId: string;
};
export type CashSettingsGetApiResponse =
  /** status 200 OK */ CashSettingsResponse;
export type CashSettingsGetApiArg = void;
export type MaterialSettingsGetApiResponse =
  /** status 200 OK */ MaterialSettingsResponse;
export type MaterialSettingsGetApiArg = void;
export type SiteTypesListApiResponse =
  /** status 200 OK */ ItemsResponseOfSiteTypeResponse;
export type SiteTypesListApiArg = {
  /** Inclure les types désactivés. */
  includeInactive?: boolean;
};
export type SiteTypesCreateApiResponse =
  /** status 201 Created */ SiteTypeResponse;
export type SiteTypesCreateApiArg = {
  createSiteTypeRequest: CreateSiteTypeRequest;
};
export type SiteTypesDeleteApiResponse = unknown;
export type SiteTypesDeleteApiArg = {
  siteTypeId: string;
};
export type SiteTypesUpdateApiResponse = /** status 200 OK */ SiteTypeResponse;
export type SiteTypesUpdateApiArg = {
  siteTypeId: string;
  updateSiteTypeRequest: UpdateSiteTypeRequest;
};
export type SiteTypesActivateApiResponse =
  /** status 200 OK */ SiteTypeResponse;
export type SiteTypesActivateApiArg = {
  siteTypeId: string;
};
export type SiteTypesDeactivateApiResponse =
  /** status 200 OK */ SiteTypeResponse;
export type SiteTypesDeactivateApiArg = {
  siteTypeId: string;
};
export type SitesListApiResponse =
  /** status 200 OK */ PagedResultOfSiteResponse;
export type SitesListApiArg = {
  /** Recherche dans le code et les noms. */
  q?: string;
  /** Type d'ouvrage. */
  type?: string;
  /** Nom de la wilaya. */
  wilaya?: string;
  /** Inclure les chantiers archivés. */
  includeArchived?: boolean;
  /** Tri : `name` (défaut), `-name`, `code`, `-code`, `createdAt`, `-createdAt`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type SitesCreateApiResponse = /** status 201 Created */ SiteResponse;
export type SitesCreateApiArg = {
  createSiteRequest: CreateSiteRequest;
};
export type SitesSuggestCodeApiResponse =
  /** status 200 OK */ SiteCodeSuggestion;
export type SitesSuggestCodeApiArg = {
  /** Type d'ouvrage. */
  type: string;
  /** Nom du chantier, dont on tire le code. */
  name?: string;
};
export type SitesGetApiResponse = /** status 200 OK */ SiteResponse;
export type SitesGetApiArg = {
  siteId: string;
};
export type SitesUpdateApiResponse = /** status 200 OK */ SiteResponse;
export type SitesUpdateApiArg = {
  siteId: string;
  updateSiteRequest: UpdateSiteRequest;
};
export type SitesArchiveApiResponse = /** status 200 OK */ SiteResponse;
export type SitesArchiveApiArg = {
  siteId: string;
};
export type DeliveriesListApiResponse =
  /** status 200 OK */ PagedResultOfDeliveryResponse;
export type DeliveriesListApiArg = {
  siteId: string;
  /** Livraisons d'une demande. */
  requestId?: string;
  /** `true` : seulement les livraisons non rattachées (à traiter). */
  unattached?: boolean;
  /** `true` : seulement les livraisons reçues avec réserve. */
  withReserve?: boolean;
  /** `true` : seulement les livraisons sans n° de BL ni photo (« à compléter »). */
  missingNote?: boolean;
  /** `Recorded` ou `Cancelled`. */
  status?: DeliveryStatus;
  /** Limiter à un fournisseur du catalogue. */
  supplierId?: string;
  /** Limiter à un produit du catalogue. */
  productId?: string;
  /** Recherche dans le numéro (`LIV-006`), le n° de BL, le produit et le fournisseur. */
  q?: string;
  /** Date de livraison à partir de (incluse). */
  from?: null | string;
  /** Date de livraison jusqu'à (incluse). */
  to?: null | string;
  /** `deliveryDate`, `-deliveryDate`, `number`, `-number` ; par défaut les plus récentes d'abord. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type DeliveriesCreateApiResponse =
  | /** status 200 OK */ DeliveryDetailResponse
  | /** status 201 Created */ DeliveryDetailResponse;
export type DeliveriesCreateApiArg = {
  siteId: string;
  createDeliveryRequest: CreateDeliveryRequest;
};
export type DeliveriesGetApiResponse =
  /** status 200 OK */ DeliveryDetailResponse;
export type DeliveriesGetApiArg = {
  siteId: string;
  deliveryId: string;
};
export type DeliveriesUpdateApiResponse =
  /** status 200 OK */ DeliveryDetailResponse;
export type DeliveriesUpdateApiArg = {
  siteId: string;
  deliveryId: string;
  updateDeliveryRequest: UpdateDeliveryRequest;
};
export type DeliveriesAttachApiResponse =
  /** status 200 OK */ DeliveryDetailResponse;
export type DeliveriesAttachApiArg = {
  siteId: string;
  deliveryId: string;
  attachBody: AttachBody;
};
export type DeliveriesCancelApiResponse =
  /** status 200 OK */ DeliveryDetailResponse;
export type DeliveriesCancelApiArg = {
  siteId: string;
  deliveryId: string;
  reasonBody: ReasonBody;
};
export type PhotosCreateApiResponse =
  /** status 200 OK */ PhotoResponse | /** status 201 Created */ PhotoResponse;
export type PhotosCreateApiArg = {
  siteId: string;
  deliveryId: string;
  createPhotoRequest: CreatePhotoRequest;
};
export type FollowUpGetApiResponse = /** status 200 OK */ FollowUpResponse;
export type FollowUpGetApiArg = {
  siteId: string;
};
export type SiteMembersListApiResponse =
  /** status 200 OK */ ItemsResponseOfSiteMemberResponse;
export type SiteMembersListApiArg = {
  siteId: string;
};
export type SiteMembersRemoveApiResponse = unknown;
export type SiteMembersRemoveApiArg = {
  siteId: string;
  userId: string;
};
export type SiteMembersAssignApiResponse =
  | /** status 200 OK */ SiteMemberResponse
  | /** status 201 Created */ SiteMemberResponse;
export type SiteMembersAssignApiArg = {
  siteId: string;
  userId: string;
};
export type PhotosDownloadApiResponse =
  /** status 200 Le fichier JPEG (métadonnées EXIF retirées). */ Blob;
export type PhotosDownloadApiArg = {
  siteId: string;
  photoId: string;
};
export type PhotosUploadApiResponse = /** status 200 OK */ PhotoResponse;
export type PhotosUploadApiArg = {
  siteId: string;
  photoId: string;
  /** Le fichier JPEG lui-même (5 Mo au plus) ; `Content-Type: image/jpeg`. */
  body: Blob;
};
export type PurchaseOrdersCreateApiResponse =
  | /** status 200 OK */ PurchaseOrderResponse
  | /** status 201 Created */ PurchaseOrderResponse;
export type PurchaseOrdersCreateApiArg = {
  siteId: string;
  createPurchaseOrderRequest: CreatePurchaseOrderRequest;
};
export type PurchaseOrdersGetApiResponse =
  /** status 200 OK */ PurchaseOrderDetailResponse;
export type PurchaseOrdersGetApiArg = {
  siteId: string;
  purchaseOrderId: string;
};
export type RequestGroupsCreateApiResponse =
  | /** status 200 OK */ RequestGroupResponse
  | /** status 201 Created */ RequestGroupResponse;
export type RequestGroupsCreateApiArg = {
  siteId: string;
  createRequestGroupRequest: CreateRequestGroupRequest;
};
export type RequestsListApiResponse =
  /** status 200 OK */ PagedResultOfMaterialRequestResponse;
export type RequestsListApiArg = {
  siteId: string;
  /** `toFollow` (défaut), `toApprove`, `toOrder`, `expected`, `late` (date de besoin ou livraison prévue dépassée), `toReceive`, `received`, `closed` ou `archived`. Les demandes archivées ne figurent que dans `archived`. */
  view?: string;
  /** Seulement mes demandes. */
  mine?: boolean;
  /** Limiter à un statut. */
  status?: RequestStatus;
  /** Limiter à une urgence. */
  priority?: Priority;
  /** Limiter à une zone. */
  zoneId?: string;
  /** Limiter à un produit du catalogue. */
  productId?: string;
  /** Limiter aux demandes dont la commande active est chez ce fournisseur. */
  supplierId?: string;
  /** Date de besoin à partir de (incluse). */
  from?: null | string;
  /** Date de besoin jusqu'à (incluse). */
  to?: null | string;
  /** Recherche dans le numéro (`DEM-014`), le produit et la remarque. */
  q?: string;
  /** `neededBy`, `-neededBy`, `number`, `-number`, `createdAt`, `-createdAt`, `priority` ; par défaut les plus urgentes d'abord (vue à suivre) ou par date de besoin. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type RequestsCreateApiResponse =
  | /** status 200 OK */ MaterialRequestDetailResponse
  | /** status 201 Created */ MaterialRequestDetailResponse;
export type RequestsCreateApiArg = {
  siteId: string;
  createRequestRequest: CreateRequestRequest;
};
export type RequestsApproveBatchApiResponse =
  /** status 200 OK */ BatchResponse;
export type RequestsApproveBatchApiArg = {
  siteId: string;
  requestIdsBody: RequestIdsBody;
};
export type RequestsArchiveBatchApiResponse =
  /** status 200 OK */ BatchResponse;
export type RequestsArchiveBatchApiArg = {
  siteId: string;
  requestIdsBody: RequestIdsBody;
};
export type RequestsGetApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsGetApiArg = {
  siteId: string;
  requestId: string;
};
export type RequestsUpdateApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsUpdateApiArg = {
  siteId: string;
  requestId: string;
  updateRequestRequest: UpdateRequestRequest;
};
export type RequestsApproveApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsApproveApiArg = {
  siteId: string;
  requestId: string;
  approveBody: ApproveBody;
};
export type RequestsArchiveApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsArchiveApiArg = {
  siteId: string;
  requestId: string;
};
export type RequestsCancelApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsCancelApiArg = {
  siteId: string;
  requestId: string;
  reasonBody: ReasonBody;
};
export type RequestsLinkProductApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsLinkProductApiArg = {
  siteId: string;
  requestId: string;
  linkProductBody: LinkProductBody;
};
export type OrdersCreateApiResponse =
  | /** status 200 OK */ MaterialRequestDetailResponse
  | /** status 201 Created */ MaterialRequestDetailResponse;
export type OrdersCreateApiArg = {
  siteId: string;
  requestId: string;
  createOrderRequest: CreateOrderRequest;
};
export type OrdersUpdateApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type OrdersUpdateApiArg = {
  siteId: string;
  requestId: string;
  updateOrderRequest: UpdateOrderRequest;
};
export type OrdersCancelApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type OrdersCancelApiArg = {
  siteId: string;
  requestId: string;
  reasonBody: ReasonBody;
};
export type RequestsReceiveApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsReceiveApiArg = {
  siteId: string;
  requestId: string;
  receiveBody: ReceiveBody;
};
export type RequestsRejectApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsRejectApiArg = {
  siteId: string;
  requestId: string;
  reasonBody: ReasonBody;
};
export type RequestsRestoreApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsRestoreApiArg = {
  siteId: string;
  requestId: string;
};
export type RequestsSettleApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsSettleApiArg = {
  siteId: string;
  requestId: string;
  reasonBody: ReasonBody;
};
export type RequestsSetSubStatusApiResponse =
  /** status 200 OK */ MaterialRequestDetailResponse;
export type RequestsSetSubStatusApiArg = {
  siteId: string;
  requestId: string;
  setSubStatusBody: SetSubStatusBody;
};
export type SitesRestoreApiResponse = /** status 200 OK */ SiteResponse;
export type SitesRestoreApiArg = {
  siteId: string;
};
export type WorkTasksListApiResponse =
  /** status 200 OK */ PagedResultOfWorkTaskResponse;
export type WorkTasksListApiArg = {
  /** Chantier. */
  siteId: string;
  /** Limiter à une zone. */
  zoneId?: string;
  /** Limiter à une personne. */
  tierId?: string;
  /** Limiter à un statut. */
  taskStatus?: WorkTaskStatus;
  /** Limiter aux tâches terminées dans un mois (`AAAA-MM`). */
  month?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type WorkTasksCreateApiResponse =
  /** status 200 OK */ ItemsResponseOfWorkTaskResponse;
export type WorkTasksCreateApiArg = {
  siteId: string;
  createWorkTasksRequest: CreateWorkTasksRequest;
};
export type WorkTasksUpdateApiResponse = /** status 200 OK */ WorkTaskResponse;
export type WorkTasksUpdateApiArg = {
  siteId: string;
  taskId: string;
  updateWorkTaskRequest: UpdateWorkTaskRequest;
};
export type WorkTasksAcceptApiResponse = /** status 200 OK */ WorkTaskResponse;
export type WorkTasksAcceptApiArg = {
  siteId: string;
  taskId: string;
};
export type WorkTasksCancelApiResponse = /** status 200 OK */ WorkTaskResponse;
export type WorkTasksCancelApiArg = {
  siteId: string;
  taskId: string;
  cancelTaskBody: CancelTaskBody;
};
export type WorkTasksCompleteApiResponse =
  /** status 200 OK */ WorkTaskResponse;
export type WorkTasksCompleteApiArg = {
  siteId: string;
  taskId: string;
  completeTaskBody: CompleteTaskBody;
};
export type WorkTasksProgressApiResponse =
  /** status 200 OK */ WorkTaskResponse;
export type WorkTasksProgressApiArg = {
  siteId: string;
  taskId: string;
  taskProgressBody: TaskProgressBody;
};
export type WorkTasksStartApiResponse = /** status 200 OK */ WorkTaskResponse;
export type WorkTasksStartApiArg = {
  siteId: string;
  taskId: string;
};
export type SiteTiersListApiResponse =
  /** status 200 OK */ ItemsResponseOfSiteTierResponse;
export type SiteTiersListApiArg = {
  siteId: string;
};
export type SiteTiersRemoveApiResponse = unknown;
export type SiteTiersRemoveApiArg = {
  siteId: string;
  tierId: string;
};
export type SiteTiersAssignApiResponse =
  | /** status 200 OK */ SiteTierResponse
  | /** status 201 Created */ SiteTierResponse;
export type SiteTiersAssignApiArg = {
  siteId: string;
  tierId: string;
};
export type WorkTasksReportApiResponse =
  /** status 200 OK */ WorkReportResponse;
export type WorkTasksReportApiArg = {
  /** Chantier. */
  siteId: string;
  /** Mois (`AAAA-MM`) ; absent : tout le chantier. */
  month?: string;
};
export type WorkTasksZoneWorkersApiResponse =
  /** status 200 OK */ ItemsResponseOfZoneWorkerResponse;
export type WorkTasksZoneWorkersApiArg = {
  siteId: string;
};
export type ZonesListApiResponse =
  /** status 200 OK */ CursorPageOfZoneResponse;
export type ZonesListApiArg = {
  siteId: string;
  /** Limiter à un bloc. */
  block?: string;
  /** Recherche dans le bloc et le libellé. */
  q?: string;
  /** Inclure les zones archivées. */
  includeArchived?: boolean;
  /** Taille de page (1 à 200). */
  pageSize?: number;
  /** `nextCursor` de la page précédente (opaque). */
  cursor?: string;
};
export type ZonesCreateApiResponse =
  /** status 200 OK */ ZoneResponse | /** status 201 Created */ ZoneResponse;
export type ZonesCreateApiArg = {
  siteId: string;
  createZoneRequest: CreateZoneRequest;
};
export type ZonesCreateStructureApiResponse =
  | /** status 200 OK */ ZoneStructureResult
  | /** status 201 Created */ ZoneStructureResult;
export type ZonesCreateStructureApiArg = {
  siteId: string;
  createZoneStructureRequest: CreateZoneStructureRequest;
};
export type ZonesDeleteApiResponse = unknown;
export type ZonesDeleteApiArg = {
  siteId: string;
  zoneId: string;
};
export type ZonesGetApiResponse = /** status 200 OK */ ZoneResponse;
export type ZonesGetApiArg = {
  siteId: string;
  zoneId: string;
};
export type ZonesUpdateApiResponse = /** status 200 OK */ ZoneResponse;
export type ZonesUpdateApiArg = {
  siteId: string;
  zoneId: string;
  updateZoneRequest: UpdateZoneRequest;
};
export type ZonesArchiveApiResponse = /** status 200 OK */ ZoneResponse;
export type ZonesArchiveApiArg = {
  siteId: string;
  zoneId: string;
};
export type ZonesDuplicateApiResponse =
  | /** status 200 OK */ ZoneStructureResult
  | /** status 201 Created */ ZoneStructureResult;
export type ZonesDuplicateApiArg = {
  siteId: string;
  zoneId: string;
  duplicateZoneRequest: DuplicateZoneRequest;
};
export type ZonesRestoreApiResponse = /** status 200 OK */ ZoneResponse;
export type ZonesRestoreApiArg = {
  siteId: string;
  zoneId: string;
};
export type SuppliersListApiResponse =
  /** status 200 OK */ PagedResultOfSupplierResponse;
export type SuppliersListApiArg = {
  /** Recherche dans le nom. */
  q?: string;
  /** Limiter aux fournisseurs actifs (`true`) ou désactivés (`false`). */
  isActive?: boolean;
  /** `name` (défaut), `-name`, `createdAt`, `-createdAt`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type SuppliersCreateApiResponse =
  /** status 201 Created */ SupplierResponse;
export type SuppliersCreateApiArg = {
  createSupplierRequest: CreateSupplierRequest;
};
export type SuppliersGetApiResponse = /** status 200 OK */ SupplierResponse;
export type SuppliersGetApiArg = {
  supplierId: string;
};
export type SuppliersUpdateApiResponse = /** status 200 OK */ SupplierResponse;
export type SuppliersUpdateApiArg = {
  supplierId: string;
  updateSupplierRequest: UpdateSupplierRequest;
};
export type SuppliersActivateApiResponse =
  /** status 200 OK */ SupplierResponse;
export type SuppliersActivateApiArg = {
  supplierId: string;
};
export type SuppliersDeactivateApiResponse =
  /** status 200 OK */ SupplierResponse;
export type SuppliersDeactivateApiArg = {
  supplierId: string;
};
export type SyncChangesApiResponse = /** status 200 OK */ SyncPullResponse;
export type SyncChangesApiArg = {
  /** Curseur reçu du serveur ; absent ou `0` = première synchronisation. */
  since?: string;
  /** Limiter à un chantier (404 s'il n'est pas affecté) ; absent = tous les chantiers visibles. */
  siteId?: string;
  /** Nombre de lignes par page (1 à 500, 200 par défaut). */
  limit?: number;
};
export type SyncPushApiResponse = /** status 200 OK */ SyncPushResponse;
export type SyncPushApiArg = {
  syncPushRequest: SyncPushRequest;
};
export type TiersListApiResponse =
  /** status 200 OK */ PagedResultOfTierResponse;
export type TiersListApiArg = {
  /** Recherche dans le nom. */
  q?: string;
  /** Limiter aux personnes ayant ce métier. */
  tradeId?: string;
  /** Limiter aux personnes actives (`true`) ou désactivées (`false`). */
  isActive?: boolean;
  /** `name` (défaut), `-name`, `createdAt`, `-createdAt`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type TiersCreateApiResponse = /** status 201 Created */ TierResponse;
export type TiersCreateApiArg = {
  createTierRequest: CreateTierRequest;
};
export type TiersGetApiResponse = /** status 200 OK */ TierResponse;
export type TiersGetApiArg = {
  tierId: string;
};
export type TiersUpdateApiResponse = /** status 200 OK */ TierResponse;
export type TiersUpdateApiArg = {
  tierId: string;
  updateTierRequest: UpdateTierRequest;
};
export type TiersActivateApiResponse = /** status 200 OK */ TierResponse;
export type TiersActivateApiArg = {
  tierId: string;
};
export type TiersDeactivateApiResponse = /** status 200 OK */ TierResponse;
export type TiersDeactivateApiArg = {
  tierId: string;
};
export type TradesListApiResponse =
  /** status 200 OK */ ItemsResponseOfTradeResponse;
export type TradesListApiArg = {
  /** Inclure les métiers désactivés. */
  includeInactive?: boolean;
};
export type TradesCreateApiResponse = /** status 201 Created */ TradeResponse;
export type TradesCreateApiArg = {
  createTradeRequest: CreateTradeRequest;
};
export type TradesUpdateApiResponse = /** status 200 OK */ TradeResponse;
export type TradesUpdateApiArg = {
  tradeId: string;
  updateTradeRequest: UpdateTradeRequest;
};
export type TradesActivateApiResponse = /** status 200 OK */ TradeResponse;
export type TradesActivateApiArg = {
  tradeId: string;
};
export type TradesDeactivateApiResponse = /** status 200 OK */ TradeResponse;
export type TradesDeactivateApiArg = {
  tradeId: string;
};
export type UnitsListApiResponse =
  /** status 200 OK */ ItemsResponseOfUnitResponse;
export type UnitsListApiArg = {
  /** Inclure les unités désactivées. */
  includeInactive?: boolean;
};
export type UnitsUpdateApiResponse = /** status 200 OK */ UnitResponse;
export type UnitsUpdateApiArg = {
  unitId: string;
  updateUnitRequest: UpdateUnitRequest;
};
export type UnitsActivateApiResponse = /** status 200 OK */ UnitResponse;
export type UnitsActivateApiArg = {
  unitId: string;
};
export type UnitsDeactivateApiResponse = /** status 200 OK */ UnitResponse;
export type UnitsDeactivateApiArg = {
  unitId: string;
};
export type UsersListApiResponse =
  /** status 200 OK */ PagedResultOfUserResponse;
export type UsersListApiArg = {
  /** Recherche dans le nom complet et l'identifiant. */
  q?: string;
  /** Limiter à un rôle. */
  roleName?: string;
  /** Limiter aux comptes actifs (`true`) ou désactivés (`false`). */
  isActive?: boolean;
  /** `fullName` (défaut), `-fullName`, `userName`, `-userName`, `createdAt`, `-createdAt`. */
  sort?: string;
  /** Numéro de page, à partir de 1. */
  page?: number;
  /** Taille de page (1 à 200). */
  pageSize?: number;
};
export type UsersCreateApiResponse =
  /** status 201 Created */ UserCredentialsResponse;
export type UsersCreateApiArg = {
  createUserRequest: CreateUserRequest;
};
export type UsersGetApiResponse = /** status 200 OK */ UserResponse;
export type UsersGetApiArg = {
  userId: string;
};
export type UsersUpdateApiResponse = /** status 200 OK */ UserResponse;
export type UsersUpdateApiArg = {
  userId: string;
  updateUserRequest: UpdateUserRequest;
};
export type UsersActivateApiResponse = /** status 200 OK */ UserResponse;
export type UsersActivateApiArg = {
  userId: string;
};
export type UsersDeactivateApiResponse = /** status 200 OK */ UserResponse;
export type UsersDeactivateApiArg = {
  userId: string;
};
export type UsersResetPasswordApiResponse =
  /** status 200 OK */ UserCredentialsResponse;
export type UsersResetPasswordApiArg = {
  userId: string;
};
export type PayrollPersonKind = "Worker" | "User";
export type AttendanceType = "Absent" | "HalfDay" | "Late";
export type AttendanceMarkResponse = {
  date: string;
  type: AttendanceType;
  note: null | string;
  /** Auteur de la dernière saisie. */
  recordedByName: null | string;
  /** Date de la dernière saisie. */
  recordedAt: string;
};
export type AttendanceRow = {
  tierId: string;
  kind: PayrollPersonKind;
  fullName: string;
  isActive: boolean;
  /** Jours d'absence du mois (une demi-journée compte 0,5). */
  absenceDays: number;
  /** Nombre de retards. */
  lateCount: number;
  /** Jours qui ne sont pas des jours de présence. */
  marks: AttendanceMarkResponse[];
};
export type AttendanceMonthResponse = {
  /** Mois (`AAAA-MM`). */
  month: string;
  /** Date du jour à Alger : aucun pointage après elle. */
  today: string;
  rows: AttendanceRow[];
};
export type ProblemDetails = {
  /** URI stable du type d'erreur, dérivée de `code`. */
  type: string;
  title: string;
  /** Code HTTP. */
  status: number;
  detail?: string;
  instance?: null | string;
  /** Code métier stable (`VALIDATION`, `INTROUVABLE`, `ZONE_EXISTANTE`...). Ensemble ouvert : un client ignore un code qu'il ne connaît pas et affiche `title`. */
  code: string;
  /** Identifiant à communiquer au support. */
  traceId: string;
  /** Détail par champ (400 `VALIDATION`) : nom du champ en camelCase, puis les messages. */
  errors?: {
    [key: string]: string[];
  };
  /** 409 `CONFLIT_VERSION` : état actuel de la ressource (même JSON que sa réponse REST). */
  current?: object;
};
export type SetAttendanceRequest = {
  type: null | AttendanceType;
  /** Motif ou remarque. */
  note?: null | string;
};
export type ChangePasswordRequest = {
  /** Mot de passe actuel (ou provisoire). */
  currentPassword: string;
  /** Nouveau mot de passe ; sinon 422 `MOT_DE_PASSE_FAIBLE`. */
  newPassword: string;
};
export type AuthUserResponse = {
  id: string;
  userName: string;
  fullName: string;
  role: string;
  language: string;
  mustChangePassword: boolean;
};
export type AuthResult = {
  user: AuthUserResponse;
  accessToken?: null | string;
  refreshToken?: null | string;
  expiresIn?: null | number;
};
export type LoginRequest = {
  /** Identifiant de connexion. */
  userName: string;
  /** Mot de passe. */
  password: string;
  /** `true` : jetons (mobile) ; `false` : cookie de session (web). */
  isAppMobile?: boolean;
};
export type LogoutRequest = {
  /** Jeton de rafraîchissement à révoquer (mobile). */
  refreshToken?: null | string;
};
export type MeResponse = {
  id: string;
  userName: string;
  fullName: string;
  phoneNumber: null | string;
  role: string;
  language: string;
  permissions: string[];
  permissionsVersion: string;
  mustChangePassword: boolean;
};
export type UpdateLanguageRequest = {
  /** `fr` ou `ar`. */
  language: string;
};
export type RefreshRequest = {
  /** Jeton de rafraîchissement reçu à la connexion ou au dernier renouvellement (il n'est valable qu'une fois). */
  refreshToken: string;
};
export type CashAdvanceSite = {
  siteId: string;
  siteCode: string;
  total: number;
  rejectedTotal: number;
};
export type CashAdvancePerson = {
  tierId: string;
  fullName: string;
  total: number;
  rejectedTotal: number;
  sites: CashAdvanceSite[];
};
export type CashAdvancesResponse = {
  month: string;
  total: number;
  rejectedTotal: number;
  items: CashAdvancePerson[];
};
export type CashBoxStatus = "Open" | "Closed";
export type CashBoxMark =
  | "LowBalance"
  | "Negative"
  | "Overdraft"
  | "PendingConfirmation"
  | "HolderDisabled";
export type CashBoxResponse = {
  id: string;
  clientId: null | string;
  number: string;
  siteId: string;
  siteCode: string;
  siteName: string;
  siteNameAr: null | string;
  holderUserId: string;
  holderName: string;
  status: CashBoxStatus;
  openedOn: string;
  closedAt: null | string;
  closedByName: null | string;
  lowBalanceThreshold: null | number;
  balance: number;
  available: number;
  pendingFundingAmount: number;
  pendingReturnAmount: number;
  receivedAmount: number;
  returnedAmount: number;
  spentAmount: number;
  toControlCount: number;
  toControlAmount: number;
  rejectedAmount: number;
  lastHolderOperationAt: null | string;
  marks: CashBoxMark[];
  version: string;
  createdAt: string;
  createdByName: null | string;
};
export type CashTransferKind = "Funding" | "Return";
export type PaymentMode = "Cash" | "Cheque" | "BankTransfer";
export type CashTransferStatus =
  "AwaitingConfirmation" | "Confirmed" | "Disputed" | "Cancelled";
export type CashDisputeResponse = {
  reasonCode: string;
  note: null | string;
  receivedAmount: null | number;
  byName: null | string;
  at: string;
};
export type CashCancellationResponse = {
  reasonCode: null | string;
  note: null | string;
  byName: null | string;
  at: string;
};
export type CashTransferMark = "PossibleDuplicate";
export type CashTransferResponse = {
  id: string;
  clientId: null | string;
  clientCreatedAt: null | string;
  cashBoxId: string;
  siteId: string;
  siteCode: string;
  kind: CashTransferKind;
  number: string;
  amount: number;
  date: string;
  paymentMode: PaymentMode;
  reference: null | string;
  note: null | string;
  status: CashTransferStatus;
  observedByDirection: boolean;
  dispute: null | CashDisputeResponse;
  confirmedAt: null | string;
  confirmedByName: null | string;
  cancellation: null | CashCancellationResponse;
  marks: CashTransferMark[];
  version: string;
  createdAt: string;
  createdByName: null | string;
};
export type CashExpenseStatus =
  "Submitted" | "NeedsInfo" | "Approved" | "Rejected" | "Cancelled";
export type CashReviewResponse = {
  reasonCode: null | string;
  note: null | string;
  byName: null | string;
  at: string;
};
export type CashMovedRef = {
  expenseId: string;
  cashBoxId: string;
  siteCode: string;
  number: string;
};
export type CashExpenseMark =
  | "Overdraft"
  | "LargeAmount"
  | "NoProof"
  | "PhotoPending"
  | "PossibleDuplicate"
  | "Old";
export type CashExpenseResponse = {
  id: string;
  clientId: null | string;
  clientCreatedAt: null | string;
  cashBoxId: string;
  siteId: string;
  siteCode: string;
  holderUserId: string;
  holderName: string;
  /** Numero `DEC-nnn` du chantier, donne par le serveur ; jamais reutilise. */
  number: string;
  amount: number;
  date: string;
  categoryId: string;
  categoryNameFr: string;
  categoryNameAr: null | string;
  tierId: null | string;
  /** Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi. */
  beneficiaryName: null | string;
  note: null | string;
  noProofReasonCode: null | string;
  status: CashExpenseStatus;
  review: null | CashReviewResponse;
  holderReply: null | string;
  cancellation: null | CashCancellationResponse;
  movedTo: null | CashMovedRef;
  movedFrom: null | CashMovedRef;
  /** Photos dont le fichier est recu. */
  photoCount: number;
  /** Photos annoncees dont le fichier n'est pas encore arrive. */
  pendingPhotoCount: number;
  marks: CashExpenseMark[];
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type CashClosureBlockers = {
  balance: number;
  pendingTransfers: string[];
  expensesToControl: string[];
};
export type CashBoxDetailResponse = {
  cashBox: CashBoxResponse;
  pendingTransfers: CashTransferResponse[];
  expensesToComplete: CashExpenseResponse[];
  recentlyRejected: CashExpenseResponse[];
  closureBlockers: null | CashClosureBlockers;
};
export type OpenCashBoxRequest = {
  /** Chef de chantier actif, affecté au chantier. */
  holderUserId: string;
  /** Chantier non archivé, sans caisse ouverte pour ce chef. Il ne change jamais. */
  siteId: string;
  /** Date de remise complète, jamais future (heure d'Algérie) ; absente : aujourd'hui. */
  date?: null | string;
  /** Seuil « solde bas », facultatif (0 ou plus). */
  lowBalanceThreshold?: null | number;
  /** Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro. */
  clientId: string;
  /** « Saisi le » de l'appareil : information seulement. */
  clientCreatedAt?: null | string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. */
  amount: number;
  paymentMode: null | PaymentMode;
  /** Référence (n° de chèque...), 50 caractères au plus. */
  reference?: null | string;
  note?: null | string;
};
export type CashSiteRef = {
  siteId: string;
  code: string;
  name: string;
  nameAr: null | string;
};
export type CashEligibleHolder = {
  userId: string;
  fullName: string;
  sites: CashSiteRef[];
};
export type CashEligibleHoldersResponse = {
  items: CashEligibleHolder[];
};
export type CashPersonRef = {
  userId: string;
  fullName: string;
};
export type CashFiltersResponse = {
  holders: CashPersonRef[];
  sites: CashSiteRef[];
};
export type CashMineResponse = {
  items: CashBoxResponse[];
  totalBalance: number;
};
export type PhotoContentStatus = "Pending" | "Uploaded";
export type CashExpensePhotoItem = {
  id: string;
  contentStatus: PhotoContentStatus;
  sizeBytes: number;
  takenAt: string;
  createdAt: string;
  createdByName: null | string;
};
export type CashEventType =
  | "Created"
  | "ThresholdChanged"
  | "Confirmed"
  | "Disputed"
  | "Cancelled"
  | "Updated"
  | "PhotoAdded"
  | "PhotoRemoved"
  | "Approved"
  | "InfoRequested"
  | "Rejected"
  | "ReviewUndone"
  | "Resubmitted"
  | "Closed";
export type FieldChange = {
  field: string;
  old: null | string;
  new: null | string;
};
export type CashEventSource = "Api" | "Sync";
export type CashHistoryItem = {
  id: string;
  type: CashEventType;
  fromStatus: null | CashExpenseStatus;
  toStatus: null | CashExpenseStatus;
  reasonCode: null | string;
  reasonNote: null | string;
  changes: null | FieldChange[];
  actorName: null | string;
  occurredAt: string;
  deviceAt: null | string;
  source: CashEventSource;
};
export type CashExpenseDetailResponse = {
  photos: CashExpensePhotoItem[];
  history: CashHistoryItem[];
  id: string;
  clientId: null | string;
  clientCreatedAt: null | string;
  cashBoxId: string;
  siteId: string;
  siteCode: string;
  holderUserId: string;
  holderName: string;
  /** Numero `DEC-nnn` du chantier, donne par le serveur ; jamais reutilise. */
  number: string;
  amount: number;
  date: string;
  categoryId: string;
  categoryNameFr: string;
  categoryNameAr: null | string;
  tierId: null | string;
  /** Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi. */
  beneficiaryName: null | string;
  note: null | string;
  noProofReasonCode: null | string;
  status: CashExpenseStatus;
  review: null | CashReviewResponse;
  holderReply: null | string;
  cancellation: null | CashCancellationResponse;
  movedTo: null | CashMovedRef;
  movedFrom: null | CashMovedRef;
  /** Photos dont le fichier est recu. */
  photoCount: number;
  /** Photos annoncees dont le fichier n'est pas encore arrive. */
  pendingPhotoCount: number;
  marks: CashExpenseMark[];
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type CashExpenseResult = {
  expense: CashExpenseDetailResponse;
  cashBoxes: CashBoxResponse[];
};
export type CreateCashExpenseRequest = {
  /** Identifiant généré par le client : un renvoi donne 200 et la même dépense, sans nouveau numéro. */
  clientId: string;
  /** « Saisi le » de l'appareil : information seulement. */
  clientCreatedAt?: null | string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé. */
  amount: number;
  /** Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 `DATE_INVALIDE` sinon. */
  date?: null | string;
  categoryId: string;
  /** Personne payée du chantier de la caisse : obligatoire pour une catégorie `requiresPerson`, refusée sinon. */
  tierId?: null | string;
  /** Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand `tierId` est donné. */
  beneficiaryName?: null | string;
  /** Obligatoire pour une catégorie `requiresNote` et avec le motif « sans reçu » `Other`. */
  note?: null | string;
  /** Motif « sans reçu » de la liste `noProof` ; obligatoire sans photo. */
  noProofReasonCode?: null | string;
  /** `true` : une photo va suivre (422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` sans photo ni motif). */
  withPhoto?: boolean;
};
export type UpdateCashExpenseRequest = {
  /** Version de la dépense lue (elle change aussi à l'ajout d'une photo). */
  version: string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé. */
  amount: number;
  /** Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 `DATE_INVALIDE` sinon. */
  date?: null | string;
  categoryId: string;
  /** Personne payée du chantier de la caisse : obligatoire pour une catégorie `requiresPerson`, refusée sinon. */
  tierId?: null | string;
  /** Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand `tierId` est donné. */
  beneficiaryName?: null | string;
  /** Obligatoire pour une catégorie `requiresNote` et avec le motif « sans reçu » `Other`. */
  note?: null | string;
  /** Motif « sans reçu » de la liste `noProof` ; obligatoire sans photo. */
  noProofReasonCode?: null | string;
  /** `true` : une photo va suivre (422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` sans photo ni motif). */
  withPhoto?: boolean;
};
export type ApproveCashExpenseBody = {
  /** Version de la dépense lue. */
  version: string;
};
export type CancelCashExpenseBody = {
  /** Motif de la liste `expenseCancellation`. */
  reasonCode: string;
  /** Obligatoire avec le motif `Other`. */
  reasonNote?: null | string;
};
export type MoveCashExpenseRequest = {
  /** Autre caisse ouverte du titulaire (404 si ce n'est pas la sienne, 422 `CAISSE_CLOTUREE` si elle est clôturée). */
  targetCashBoxId: string;
  /** Identifiant de la nouvelle dépense : un renvoi donne 200 et la même dépense, sans nouveau numéro. */
  newClientId: string;
  /** Autre personne payée, si celle de la dépense n'est pas affectée au chantier de la nouvelle caisse (422 `OUVRIER_NON_AFFECTE`). */
  tierId?: null | string;
};
export type CashPhotoResponse = {
  id: string;
  clientId: null | string;
  expenseId: string;
  cashBoxId: string;
  siteId: string;
  takenAt: string;
  contentType: string;
  sizeBytes: number;
  contentStatus: PhotoContentStatus;
  version: string;
  createdAt: string;
};
export type CreatePhotoRequest = {
  /** Identifiant généré par le téléphone : un renvoi donne 200 et les mêmes métadonnées. */
  clientId?: null | string;
  clientCreatedAt?: null | string;
  /** Heure de la prise de vue (téléphone) : information seulement. */
  takenAt?: null | string;
  /** Toujours `image/jpeg` (415 `TYPE_FICHIER_REFUSE` sinon). */
  contentType?: null | string;
  /** Taille du fichier envoyé, en octets (413 `FICHIER_TROP_GROS` au-delà de `maxPhotoBytes`). */
  sizeBytes?: null | number;
  /** Empreinte SHA-256 du fichier envoyé (64 caractères hexadécimaux) : rend l'envoi du fichier idempotent et vérifie son intégrité. */
  sha256?: null | string;
};
export type ReviewCashExpenseBody = {
  /** Version de la dépense lue. */
  version: string;
  /** Rejet seulement : motif de la liste `expenseRejection` de `GET /settings/cash`. */
  reasonCode?: null | string;
  /** Obligatoire pour une demande de complément et l'annulation d'un contrôle ; avec le motif `Other` d'un rejet. */
  reasonNote?: null | string;
};
export type ResubmitCashExpenseBody = {
  reply?: null | string;
};
export type CashTransferResult = {
  transfer: CashTransferResponse;
  cashBox: CashBoxResponse;
};
export type CreateCashFundingRequest = {
  /** Obligatoire : date de remise complète, jamais future (heure d'Algérie) ; 400 `DATE_INVALIDE` sinon. */
  date?: null | string;
  /** Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro. */
  clientId: string;
  /** « Saisi le » de l'appareil : information seulement. */
  clientCreatedAt?: null | string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. */
  amount: number;
  paymentMode: null | PaymentMode;
  /** Référence (n° de chèque...), 50 caractères au plus. */
  reference?: null | string;
  note?: null | string;
};
export type CancelCashFundingBody = {
  reasonNote: string;
};
export type DisputeCashFundingBody = {
  /** Motif de la liste `fundingDispute` de `GET /settings/cash`. */
  reasonCode: string;
  /** Obligatoire avec le motif `Other`. */
  reasonNote?: null | string;
  /** Montant réellement reçu, obligatoire avec le motif `WrongAmount` (ignoré sinon). */
  receivedAmount?: null | number;
};
export type CashLedgerKind = "Funding" | "Return" | "Expense";
export type CashLedgerLine = {
  kind: CashLedgerKind;
  id: string;
  number: string;
  date: string;
  categoryId: null | string;
  categoryNameFr: null | string;
  categoryNameAr: null | string;
  beneficiaryName: null | string;
  amount: number;
  effect: number;
  balanceAfter: number;
  status: string;
  marks: CashExpenseMark[];
  createdAt: string;
};
export type PagedResultOfCashLedgerLine = {
  items: CashLedgerLine[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type CreateCashReturnRequest = {
  /** Obligatoire : date de remise complète, jamais future (heure d'Algérie) ; 400 `DATE_INVALIDE` sinon. */
  date?: null | string;
  /** Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro. */
  clientId: string;
  /** « Saisi le » de l'appareil : information seulement. */
  clientCreatedAt?: null | string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. */
  amount: number;
  paymentMode: null | PaymentMode;
  /** Référence (n° de chèque...), 50 caractères au plus. */
  reference?: null | string;
  note?: null | string;
};
export type ObservedCashReturnRequest = {
  /** Obligatoire : date de remise complète, jamais future (heure d'Algérie). */
  date?: null | string;
  /** Pourquoi la direction constate cette restitution (le champ `note` n'est pas utilisé). */
  reasonNote: string;
  /** Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro. */
  clientId: string;
  /** « Saisi le » de l'appareil : information seulement. */
  clientCreatedAt?: null | string;
  /** Montant en dinars, supérieur à 0, 2 décimales au plus. */
  amount: number;
  paymentMode: null | PaymentMode;
  /** Référence (n° de chèque...), 50 caractères au plus. */
  reference?: null | string;
  note?: null | string;
};
export type CashReturnReasonBody = {
  reasonNote: string;
};
export type UpdateCashThresholdRequest = {
  /** Version de la caisse lue. */
  version: string;
  /** `null` retire le seuil. */
  lowBalanceThreshold?: null | number;
};
export type CashCategoryResponse = {
  id: string;
  nameFr: string;
  nameAr: null | string;
  requiresPerson: boolean;
  requiresNote: boolean;
  systemCode: null | string;
  sortOrder: number;
  isActive: boolean;
  version: string;
};
export type ItemsResponseOfCashCategoryResponse = {
  items: CashCategoryResponse[];
};
export type CreateCashCategoryRequest = {
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
  /** La personne payée se choisit dans la liste des personnes du chantier. */
  requiresPerson?: boolean;
  /** Une remarque est obligatoire. */
  requiresNote?: boolean;
  /** Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification). */
  sortOrder?: null | number;
};
export type UpdateCashCategoryRequest = {
  /** Version lue avec la catégorie ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
  /** La personne payée se choisit dans la liste des personnes du chantier. */
  requiresPerson?: boolean;
  /** Une remarque est obligatoire. */
  requiresNote?: boolean;
  /** Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification). */
  sortOrder?: null | number;
};
export type PagedResultOfCashExpenseResponse = {
  items: CashExpenseResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type CashBatchItemResult = {
  expenseId: string;
  status: string;
  code: null | string;
};
export type CashBatchResponse = {
  results: CashBatchItemResult[];
};
export type ApproveCashExpenseItem = {
  expenseId: string;
  version: string;
};
export type ApproveCashExpensesRequest = {
  items: ApproveCashExpenseItem[];
};
export type CashDuplicateItem = {
  expenseId: string;
  cashBoxId: string;
  siteCode: string;
  number: string;
  amount: number;
  date: string;
};
export type CashDuplicateCheckResponse = {
  duplicates: CashDuplicateItem[];
  advancesThisMonth: null | number;
};
export type CashHolderResponse = {
  holderUserId: string;
  holderName: string;
  openBoxCount: number;
  receivedAmount: number;
  returnedAmount: number;
  spentAmount: number;
  balance: number;
  available: number;
  toControlCount: number;
  toControlAmount: number;
  rejectedAmount: number;
  marks: CashBoxMark[];
  boxes: CashBoxResponse[];
};
export type CashHolderTotals = {
  openBoxCount: number;
  receivedAmount: number;
  returnedAmount: number;
  spentAmount: number;
  balance: number;
  available: number;
  toControlCount: number;
  toControlAmount: number;
  rejectedAmount: number;
};
export type CashHoldersResponse = {
  items: CashHolderResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
  totals: CashHolderTotals;
};
export type MeasureUnit =
  "u" | "ml" | "m2" | "m3" | "kg" | "t" | "sac" | "l" | "h" | "j" | "pj" | "ft";
export type OrderPreviewLineCommercialResponse = {
  /** Prix appliqué : celui saisi, sinon celui de la fiche. */
  unitPrice: number;
  priceUnit: MeasureUnit;
  amount: number;
  /** Prix de la fiche produit, dans la même unité. */
  productUnitPrice: number;
};
export type OrderPreviewLineResponse = {
  requestId: string;
  /** Produit du catalogue ; absent d'une demande au nom libre. */
  productId?: null | string;
  /** Code qui empêche de commander (`PRIX_PRODUIT_MANQUANT`, `PRODUIT_HORS_CATALOGUE`...) ; absent si la ligne est commandable. */
  blocker?: null | string;
  commercial?: null | OrderPreviewLineCommercialResponse;
};
export type PurchaseOrderCommercialResponse = {
  total: number;
  unpricedLineCount: number;
};
export type OrderPreviewResponse = {
  lines: OrderPreviewLineResponse[];
  commercial?: null | PurchaseOrderCommercialResponse;
};
export type OrderPreviewLineRequest = {
  requestId: string;
  /** Prix saisi, s'il diffère de la fiche produit. */
  unitPrice?: null | number;
};
export type OrderPreviewRequest = {
  /** 1 à 50 demandes distinctes. */
  lines: OrderPreviewLineRequest[];
};
export type LastSupplierResponse = {
  productId: string;
  supplierId: string;
};
export type PayMode = "Monthly" | "PerTask";
export type Quantity = {
  /** Valeur, 3 decimales au plus. */
  value: number;
  /** Code de l'unite : `u ml m2 m3 kg t sac l h j pj ft`. */
  unit: MeasureUnit;
};
export type PayslipLineResponse = {
  taskId: string;
  taskNumber: string;
  siteId: string;
  siteName: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  quantity: Quantity;
  unitPrice: number;
  /** Avancement de la tâche à la saisie, en %. */
  progress: number;
  /** Part du salaire de la tâche sur cette fiche, en %. */
  percent: number;
  amount: number;
  completedOn: null | string;
};
export type PayslipResponse = {
  id: string;
  tierId: string;
  fullName: string;
  /** Mois payé (`AAAA-MM`). */
  month: string;
  mode: PayMode;
  baseSalary: number;
  absenceDays: number;
  absenceAmount: number;
  taskAmount: number;
  bonus: number;
  deduction: number;
  netAmount: number;
  note: null | string;
  isPaid: boolean;
  paidOn: null | string;
  paidByName: null | string;
  lines: PayslipLineResponse[];
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type PayrollRow = {
  tierId: string;
  kind: PayrollPersonKind;
  fullName: string;
  isActive: boolean;
  mode: null | PayMode;
  monthlySalary: null | number;
  /** Tâches terminées jusqu'à la fin du mois et sur aucune fiche (paiement à la tâche). */
  pendingTaskCount: number;
  /** Leur montant, pour celles qui ont un prix. */
  pendingAmount: number;
  /** Tâches en attente sans prix unitaire. */
  missingRateCount: number;
  /** Avances payées par les caisses ce mois-ci (date de la dépense ; ni rejetées ni annulées). Lecture seule : rien n'est retenu sur la fiche. */
  cashAdvanceAmount: number;
  /** Jours d'absence pointés ce mois-ci (26 au plus) : ceux que reprend une nouvelle fiche au mois. */
  attendanceAbsenceDays: number;
  payslip: null | PayslipResponse;
};
export type PayrollMonthResponse = {
  month: string;
  total: number;
  paid: number;
  remaining: number;
  /** Fiches non payées du mois, toutes personnes confondues (celles qu'une prime touche). */
  unpaidCount: number;
  rows: PayrollRow[];
};
export type PayrollBonusResponse = {
  updatedCount: number;
};
export type PayrollBonusRequest = {
  /** Mois (`AAAA-MM`). */
  month: string;
  /** Prime en DZD. */
  amount: number;
  /** Identifiant de la saisie : le même envoi répété n'ajoute rien de plus. */
  operationId: string;
};
export type PayrollSkipReason = "NoTask" | "MissingRate";
export type PayrollSkipped = {
  tierId: string;
  fullName: string;
  reason: PayrollSkipReason;
};
export type PayrollGenerationResponse = {
  createdCount: number;
  skipped: PayrollSkipped[];
};
export type GeneratePayrollRequest = {
  /** Mois (`AAAA-MM`). */
  month: string;
};
export type CreatePayslipRequest = {
  /** Personne. */
  tierId: string;
  /** Mois payé (`AAAA-MM`). */
  month: string;
  /** Jours d'absence (au mois), un jour = salaire / 26. */
  absenceDays?: number;
  /** Prime en DZD. */
  bonus?: number;
  /** Autre retenue en DZD (avance, casse…). */
  deduction?: number;
  /** Remarque. */
  note?: null | string;
};
export type UpdatePayslipRequest = {
  /** Version lue avec la fiche. */
  version: string;
  /** Jours d'absence. */
  absenceDays?: number;
  /** Prime. */
  bonus?: number;
  /** Autre retenue. */
  deduction?: number;
  /** Remarque. */
  note?: null | string;
};
export type PayPayslipRequest = {
  /** Version lue : le montant payé est celui affiché. */
  version: string;
  /** Date du paiement, jamais dans le futur. */
  paidOn: null | string;
};
export type UnitRateResponse = {
  id: string;
  unit: MeasureUnit;
  unitPrice: number;
  version: string;
};
export type ItemsResponseOfUnitRateResponse = {
  items: UnitRateResponse[];
};
export type CreateUnitRateRequest = {
  unit: null | MeasureUnit;
  /** Prix d'une unité en DZD, supérieur à 0. */
  unitPrice: number;
};
export type UpdateUnitRateRequest = {
  /** Version lue avec le prix ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Prix d'une unité en DZD, supérieur à 0. */
  unitPrice: number;
};
export type PayRateResponse = {
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  unit: MeasureUnit;
  unitPrice: number;
};
export type MissingRateResponse = {
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  unit: MeasureUnit;
};
export type TierPayResponse = {
  tierId: string;
  fullName: string;
  mode: null | PayMode;
  /** Salaire mensuel (paiement au mois). */
  monthlySalary: null | number;
  /** Paiement à la tâche : tâches terminées à partir de cette date. */
  taskPayFrom: null | string;
  rates: PayRateResponse[];
  /** Travaux de la personne, non payés, sans prix unitaire. */
  missingRates: MissingRateResponse[];
  /** Absente tant que rien n'est réglé. */
  version: null | string;
};
export type PayRateBody = {
  /** Métier. */
  tradeId: string;
  unit: null | MeasureUnit;
  /** Prix d'une unité en DZD, supérieur à 0. */
  unitPrice: number;
};
export type TaskPaymentBody = {
  /** Tâche. */
  taskId: string;
  /** Prix d'une unité en DZD pour cette tâche. */
  unitPrice: number;
  /** Avancement de la tâche, en % ; absent : inchangé. */
  progress?: null | number;
  /** Part du salaire de la tâche à payer sur cette fiche, en %. */
  percent: number;
};
export type TaskPaymentRequest = {
  /** Mois (`AAAA-MM`). */
  month: null | string;
  /** Version de la fiche du mois ; absente s'il n'y en a pas. */
  slipVersion?: null | string;
  /** Tâches de la fiche. */
  tasks: null | TaskPaymentBody[];
};
export type SetTierPayRequest = {
  /** Version lue avec le réglage ; absente pour le premier réglage. */
  version?: null | string;
  mode: null | PayMode;
  /** Salaire mensuel en DZD (au mois). */
  monthlySalary?: null | number;
  /** Tâches terminées à partir de cette date (à la tâche). */
  taskPayFrom?: null | string;
  /** Prix unitaires (à la tâche). */
  rates?: null | PayRateBody[];
  payment?: null | TaskPaymentRequest;
};
export type ItemsResponseOfPayslipResponse = {
  items: PayslipResponse[];
};
export type WorkTaskZone = {
  zoneId: string;
  block: string;
  elevation: null | number;
  roomType: null | string;
  roomNumber: null | number;
  roomLabel: null | string;
  /** Superficie de la zone en m². */
  area: null | number;
};
export type WorkTaskStatus =
  "Planned" | "InProgress" | "Done" | "Accepted" | "Cancelled";
export type TaskOnPayslip = {
  percent: number;
  unitPrice: number;
  amount: number;
};
export type TaskPaymentHistory = {
  payslipId: string;
  month: string;
  progress: number;
  percent: number;
  unitPrice: number;
  amount: number;
  /** `null` : la fiche n'est pas encore payée. */
  paidOn: null | string;
  paidByName: null | string;
};
export type PayrollTaskResponse = {
  taskId: string;
  taskNumber: string;
  siteId: string;
  siteName: string;
  zone: WorkTaskZone;
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  quantity: Quantity;
  status: WorkTaskStatus;
  progress: number;
  completedOn: null | string;
  /** Part payée (fiches payées), en %. */
  paidPercent: number;
  isPaid: boolean;
  /** Part portée par les autres fiches, payées ou non : elle ne peut plus être choisie. */
  otherPercent: number;
  /** Prix de la fiche du mois, sinon du dernier paiement, sinon du réglage. */
  suggestedUnitPrice: null | number;
  onPayslip: null | TaskOnPayslip;
  /** Paiements, du plus ancien au plus récent. */
  history: TaskPaymentHistory[];
};
export type PayrollTasksResponse = {
  tierId: string;
  month: string;
  /** Version de la fiche du mois ; absente s'il n'y en a pas. */
  slipVersion: null | string;
  /** La fiche du mois est payée : ses tâches ne changent plus. */
  slipIsPaid: boolean;
  items: PayrollTaskResponse[];
};
export type ProductResponse = {
  id: string;
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe, s'il existe (sinon le nom français est affiché). */
  nameAr: null | string;
  category:
    | "Binders"
    | "Steel"
    | "Masonry"
    | "Aggregates"
    | "Admixtures"
    | "FinishingWorks"
    | "Other";
  /** Unités autorisées (codes du référentiel : `sac`, `t`, `kg`...), jamais du texte libre. */
  allowedUnits: (
    | "u"
    | "ml"
    | "m2"
    | "m3"
    | "kg"
    | "t"
    | "sac"
    | "l"
    | "h"
    | "j"
    | "pj"
    | "ft"
  )[];
  /** Unites du referentiel (skill `metier-chantier`), identifiees par leur <b>code stable</b> dans le JSON, la base et les vecteurs de calcul :
    `u ml m2 m3 kg t sac l h j pj ft`. Une quantite n'existe jamais sans unite (regle 1). */
  defaultUnit:
    | "u"
    | "ml"
    | "m2"
    | "m3"
    | "kg"
    | "t"
    | "sac"
    | "l"
    | "h"
    | "j"
    | "pj"
    | "ft";
  /** Masse d'un sac en kg (50 pour le ciment) ; obligatoire si l'unité `sac` est autorisée. Sert aux conversions sac, kg, T. */
  bagMassKg: null | number;
  /** Un produit désactivé reste affiché dans l'historique mais ne peut plus être demandé ni livré. */
  isActive: boolean;
  deactivatedAt: null | string;
  /** Jeton de concurrence (entier décimal en chaîne), à renvoyer à la modification. */
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
  /** Prix par unité en DZD hors taxes, unité par défaut en tête. <b>Absent sans `Prices.View`</b> et de toute synchronisation (ADR 0022). */
  unitPrices?:
    | null
    | {
        /** Unites du referentiel (skill `metier-chantier`), identifiees par leur <b>code stable</b> dans le JSON, la base et les vecteurs de calcul :
        `u ml m2 m3 kg t sac l h j pj ft`. Une quantite n'existe jamais sans unite (regle 1). */
        unit:
          | "u"
          | "ml"
          | "m2"
          | "m3"
          | "kg"
          | "t"
          | "sac"
          | "l"
          | "h"
          | "j"
          | "pj"
          | "ft";
        price: number;
      }[];
};
export type PagedResultOfProductResponse = {
  items: ProductResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type ProductCategory =
  | "Binders"
  | "Steel"
  | "Masonry"
  | "Aggregates"
  | "Admixtures"
  | "FinishingWorks"
  | "Other";
export type ProductUnitPriceRequest = {
  unit: null | MeasureUnit;
  /** Supérieur à 0, 2 décimales au plus. */
  price: number;
};
export type CreateProductRequest = {
  /** Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  nameFr: string;
  /** Nom en arabe (facultatif : le nom français est affiché à défaut). */
  nameAr?: null | string;
  category: null | ProductCategory;
  /** Unités autorisées (au moins une), parmi le référentiel : jamais de texte libre. */
  allowedUnits: MeasureUnit[];
  defaultUnit: null | MeasureUnit;
  /** Masse d'un sac en kg ; obligatoire si l'unité `sac` est autorisée (422 `MASSE_SAC_OBLIGATOIRE`). */
  bagMassKg?: null | number;
  /** Prix par unité en DZD hors taxes : obligatoire pour l'unité par défaut et pour chaque unité qui ne se convertit pas avec elle
    (sac, kg et T se convertissent). Demande aussi le droit `Prices.View`. */
  unitPrices: ProductUnitPriceRequest[];
};
export type UpdateProductRequest = {
  /** Version lue avec le produit ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  nameFr: string;
  /** Nom en arabe (facultatif : le nom français est affiché à défaut). */
  nameAr?: null | string;
  category: null | ProductCategory;
  /** Unités autorisées (au moins une), parmi le référentiel : jamais de texte libre. */
  allowedUnits: MeasureUnit[];
  defaultUnit: null | MeasureUnit;
  /** Masse d'un sac en kg ; obligatoire si l'unité `sac` est autorisée (422 `MASSE_SAC_OBLIGATOIRE`). */
  bagMassKg?: null | number;
  /** Prix par unité en DZD hors taxes : obligatoire pour l'unité par défaut et pour chaque unité qui ne se convertit pas avec elle
    (sac, kg et T se convertissent). Demande aussi le droit `Prices.View`. */
  unitPrices: ProductUnitPriceRequest[];
};
export type WilayaResponse = {
  code: string;
  nameFr: string;
  nameAr: string;
};
export type CommuneResponse = {
  nameFr: string;
  nameAr: string;
};
export type RequestStatus =
  | "Requested"
  | "Validated"
  | "Rejected"
  | "Ordered"
  | "PartiallyDelivered"
  | "Delivered"
  | "Received"
  | "Cancelled";
export type RequestStatusSettingResponse = {
  status: RequestStatus;
  labelFr?: null | string;
  labelAr?: null | string;
  color?: null | string;
};
export type RequestSubStatusResponse = {
  id: string;
  parentStatus: RequestStatus;
  nameFr: string;
  nameAr?: null | string;
  color: string;
  sortOrder: number;
  isActive: boolean;
  version: string;
};
export type RequestStatusCatalogResponse = {
  statuses: RequestStatusSettingResponse[];
  subStatuses: RequestSubStatusResponse[];
};
export type CreateSubStatusRequest = {
  parentStatus: null | RequestStatus;
  nameFr: string;
  nameAr?: null | string;
  /** `gray blue cyan teal green yellow orange red grape violet`. */
  color: string;
  /** Ordre d'affichage (0 à 999). */
  sortOrder?: null | number;
};
export type UpdateSubStatusRequest = {
  /** Version lue avec le sous-statut. */
  version: string;
  nameFr: string;
  nameAr?: null | string;
  /** `gray blue cyan teal green yellow orange red grape violet`. */
  color: string;
  /** Ordre d'affichage (0 à 999). */
  sortOrder?: null | number;
};
export type RequestStatusSettingRequest = {
  labelFr?: null | string;
  labelAr?: null | string;
  /** `gray blue cyan teal green yellow orange red grape violet`. */
  color?: null | string;
};
export type ProductRefResponse = {
  productId: null | string;
  name: null | string;
  nameAr: null | string;
  freeName: null | string;
};
export type RequestTemplateLineResponse = {
  product: ProductRefResponse;
  quantity: Quantity;
  productActive: boolean;
};
export type RequestTemplateResponse = {
  id: string;
  name: string;
  lines: RequestTemplateLineResponse[];
};
export type QuantityBody = {
  /** Valeur strictement positive, 3 décimales au plus ; entier pour `sac` et `u` (422 `QUANTITE_INVALIDE`, `QUANTITE_ENTIERE_REQUISE`). */
  value?: null | number;
  unit?: null | MeasureUnit;
};
export type RequestTemplateLineBody = {
  /** Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`. */
  productId?: null | string;
  /** « Autre produit » : nom libre de 3 à 100 caractères. */
  freeProductName?: null | string;
  quantity: null | QuantityBody;
};
export type CreateRequestTemplateRequest = {
  name: string;
  lines: RequestTemplateLineBody[];
};
export type RequestStatusCount = {
  status: RequestStatus;
  count: number;
};
export type Priority = "Normal" | "Urgent" | "Blocking";
export type RequestSubStatusRef = {
  id: string;
  nameFr: string;
  nameAr: null | string;
  color: string;
};
export type StatusReasonResponse = {
  code: string;
  note: null | string;
};
export type VarianceResponse = {
  value: number;
  unit: MeasureUnit;
  percent: number;
};
export type DuplicateRefResponse = {
  id: string;
  number: string;
};
export type OrderCommercialResponse = {
  unitPrice: null | number;
  amount: null | number;
  receivedValue: null | number;
  purchaseOrderNumber: null | string;
  priceUnit?: null | MeasureUnit;
};
export type OrderResponse = {
  id: string;
  supplierId: string;
  supplierName: null | string;
  orderDate: string;
  expectedDeliveryDate: null | string;
  /** Jours entre la date de besoin et la livraison prevue quand elle la depasse (avertissement, jamais un blocage) ; 0 sinon. */
  plannedAfterNeedDays: number;
  /** Remarque libre de la commande (200 caracteres), visible de tous les roles qui voient la demande, ChefChantier et ChefEquipe compris, et copiee sur leur telephone :
    ne jamais y saisir de prix, de remise ni de condition commerciale (le prix a son champ reserve a `Prices.View`). Aucun controle automatique ne peut le garantir sur un texte libre. */
  note: null | string;
  /** Jeton de concurrence de la commande (entier decimal en chaine). */
  version: string;
  /** Numero `BC-nnn` du bon qui porte cette commande ; absent d'une commande anterieure aux bons. Non commercial : visible de qui voit la demande. */
  number?: null | string;
  /** Identifiant de ce bon, pour le lire en entier ; absent d'une commande anterieure aux bons. */
  purchaseOrderId?: null | string;
  commercial?: null | OrderCommercialResponse;
};
export type MaterialRequestResponse = {
  id: string;
  siteId: string;
  /** Code du chantier (liste transversale et REST) ; absent de la synchronisation. */
  siteCode?: null | string;
  /** Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`. */
  clientId?: null | string;
  clientCreatedAt?: null | string;
  /** Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite. */
  number: string;
  /** En-tete de la demande, partage par ses lignes. */
  groupId: string;
  /** Rang de la ligne dans la demande, a partir de 1. */
  lineNumber: number;
  /** Nombre de lignes de la demande ; absent de la synchronisation (il serait perime). */
  lineCount?: null | number;
  /** Remarque generale de la demande. */
  groupNote?: null | string;
  /** Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente. */
  groupClientId?: null | string;
  /** Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation. */
  groupStatuses?: null | RequestStatusCount[];
  product: ProductRefResponse;
  /** Quantite demandee et son unite. */
  quantity: Quantity;
  zoneId?: null | string;
  /** Date de besoin (« pour le »), date complete sans fuseau. */
  neededBy: string;
  priority: Priority;
  note?: null | string;
  status: RequestStatus;
  subStatus?: null | RequestSubStatusRef;
  statusReason?: null | StatusReasonResponse;
  receivedQuantity?: null | Quantity;
  remainingQuantity?: null | Quantity;
  variance?: null | VarianceResponse;
  /** Manque definitif accepte (« solde »). */
  isSettled: boolean;
  /** Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon. */
  overdueDays: number;
  possibleDuplicateOf?: null | DuplicateRefResponse;
  order?: null | OrderResponse;
  /** Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »). */
  hasDeliveryWithoutOrder?: boolean;
  requestedById: string;
  requestedByName?: null | string;
  archivedAt?: null | string;
  archivedByName?: null | string;
  /** Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification. */
  version: string;
  createdAt: string;
  createdByName?: null | string;
  updatedAt?: null | string;
  updatedByName?: null | string;
};
export type PagedResultOfMaterialRequestResponse = {
  items: MaterialRequestResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type RoleResponse = {
  id: string;
  name: string;
  description: null | string;
  /** Rôle fixe fourni par l'application. */
  isSystem: boolean;
  /** Droits non modifiables (administrateur). */
  isLocked: boolean;
  /** Nombre de comptes qui ont ce rôle. */
  userCount: number;
  permissions: string[];
  version: string;
};
export type ItemsResponseOfRoleResponse = {
  items: RoleResponse[];
};
export type CreateRoleRequest = {
  /** Nom unique ; il ne pourra plus être changé. */
  name: string;
  /** Description facultative. */
  description?: null | string;
  /** Permissions `Ressource.Action` données au rôle. */
  permissions: string[];
};
export type PermissionResponse = {
  code: string;
  resource: string;
  action: string;
  /** Réservée au rôle Admin : ne peut être donnée à aucun autre. */
  reservedToAdmin: boolean;
  /** Réservée au rôle Direction (et Admin) : ne peut être donnée à aucun autre rôle. */
  reservedToDirection: boolean;
};
export type ItemsResponseOfPermissionResponse = {
  items: PermissionResponse[];
};
export type UpdateRoleRequest = {
  /** Version lue avec le rôle ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Description facultative. */
  description?: null | string;
  /** Liste complète des permissions du rôle. */
  permissions: string[];
};
export type RoomTypeResponse = {
  id: string;
  /** Valeur portée par `roomType` sur les zones ; ne change jamais. */
  code: string;
  nameFr: string;
  nameAr: null | string;
  /** Type de départ : se renomme et se désactive, ne se supprime pas. */
  isSystem: boolean;
  isActive: boolean;
  version: string;
};
export type ItemsResponseOfRoomTypeResponse = {
  items: RoomTypeResponse[];
};
export type CreateRoomTypeRequest = {
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type UpdateRoomTypeRequest = {
  /** Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type CashReasonsResponse = {
  noProof: string[];
  expenseCancellation: string[];
  expenseRejection: string[];
  fundingDispute: string[];
};
export type CashSettingsResponse = {
  openingEnabled: boolean;
  oldExpenseDays: number;
  largeAmountThreshold: null | number;
  maxPhotosPerExpense: number;
  maxPhotoBytes: number;
  noteMaxLength: number;
  beneficiaryMaxLength: number;
  referenceMaxLength: number;
  reasons: CashReasonsResponse;
};
export type MaterialReasonsResponse = {
  rejection: string[];
  requestCancellation: string[];
  orderCancellation: string[];
  settle: string[];
  deliveryCancellation: string[];
  reserve: string[];
};
export type MaterialSettingsResponse = {
  /** Date de besoin proposée = aujourd'hui + ce nombre de jours. */
  defaultNeededByDays: number;
  /** Tolérance de « livraison complète » en pourcentage de la quantité commandée. */
  deliveryTolerancePercent: number;
  /** Nombre maximal de photos de bon de livraison par livraison. */
  maxPhotosPerDelivery: number;
  /** Taille maximale d'une photo, en octets. */
  maxPhotoBytes: number;
  /** Longueur maximale d'une remarque. */
  noteMaxLength: number;
  reasons: MaterialReasonsResponse;
  /** Libellés et couleurs choisis pour des statuts système ; vide : ceux de l'application. */
  statusLabels: RequestStatusSettingResponse[];
};
export type SiteTypeResponse = {
  id: string;
  /** Valeur portée par `type` sur les chantiers ; ne change jamais. */
  code: string;
  nameFr: string;
  nameAr: null | string;
  /** Type de départ : se renomme et se désactive, ne se supprime pas. */
  isSystem: boolean;
  isActive: boolean;
  version: string;
};
export type ItemsResponseOfSiteTypeResponse = {
  items: SiteTypeResponse[];
};
export type CreateSiteTypeRequest = {
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type UpdateSiteTypeRequest = {
  /** Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type SiteResponse = {
  id: string;
  /** Code unique et immuable, par exemple `CH-ECO-UV18`. */
  code: string;
  name: string;
  /** Nom en arabe, s'il existe. */
  nameAr: null | string;
  type: string;
  wilaya: string;
  commune: string;
  latitude: null | number;
  longitude: null | number;
  owner: string;
  contractNumber: null | string;
  /** Montant du marché en DZD (2 décimales) ; absent sans la permission `ContractAmount.View`. */
  contractAmount?: null | number;
  /** Délai contractuel en jours calendaires. */
  delayDays: null | number;
  /** Date de l'ordre de service de démarrage. */
  odsDate: null | string;
  /** Fin contractuelle = date de l'ODS + délai, calculée par le serveur ; `null` si l'un des deux manque (« À définir »). */
  contractualEndDate: null | string;
  /** Date d'archivage ; un chantier archivé est en lecture seule. */
  archivedAt: null | string;
  /** Nom de la personne qui a archivé. */
  archivedByName: null | string;
  /** Jeton de concurrence (entier décimal en chaîne), à renvoyer à la modification. */
  version: string;
  /** Création (heure du serveur, UTC). */
  createdAt: string;
  /** Nom du créateur. */
  createdByName: null | string;
  /** Dernière modification (heure du serveur, UTC). */
  updatedAt: null | string;
  /** Nom de la dernière personne ayant modifié. */
  updatedByName: null | string;
};
export type PagedResultOfSiteResponse = {
  items: SiteResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type CreateSiteRequest = {
  /** Code unique et immuable, proposé par `GET /sites/code-suggestion`. */
  code: string;
  /** Nom du chantier (français). */
  name: string;
  /** Nom en arabe (facultatif) : affiché à la place du nom français s'il est présent. */
  nameAr?: null | string;
  /** Type d'ouvrage. */
  type: string;
  /** Wilaya (liste de référence). */
  wilaya: string;
  /** Commune (liste de la wilaya ; une saisie libre est acceptée). */
  commune: string;
  /** Latitude en degrés décimaux (va avec la longitude). */
  latitude?: null | number;
  /** Longitude en degrés décimaux (va avec la latitude). */
  longitude?: null | number;
  /** Maître d'ouvrage. */
  owner: string;
  /** Numéro du marché. */
  contractNumber?: null | string;
  /** Montant du marché en DZD, 2 décimales. */
  contractAmount?: null | number;
  /** Délai en jours calendaires (entier supérieur à 0). */
  delayDays?: null | number;
  /** Date complète de l'ordre de service de démarrage ; une date incomplète (`../03/2026`) donne `DATE_INVALIDE`. */
  odsDate?: null | string;
};
export type SiteCodeSuggestion = {
  code: string;
};
export type UpdateSiteRequest = {
  /** Version lue avec le chantier ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom du chantier (français). */
  name: string;
  /** Nom en arabe (facultatif) : affiché à la place du nom français s'il est présent. */
  nameAr?: null | string;
  /** Type d'ouvrage. */
  type: string;
  /** Wilaya (liste de référence). */
  wilaya: string;
  /** Commune (liste de la wilaya ; une saisie libre est acceptée). */
  commune: string;
  /** Latitude en degrés décimaux (va avec la longitude). */
  latitude?: null | number;
  /** Longitude en degrés décimaux (va avec la latitude). */
  longitude?: null | number;
  /** Maître d'ouvrage. */
  owner: string;
  /** Numéro du marché. */
  contractNumber?: null | string;
  /** Montant du marché en DZD, 2 décimales. */
  contractAmount?: null | number;
  /** Délai en jours calendaires (entier supérieur à 0). */
  delayDays?: null | number;
  /** Date complète de l'ordre de service de démarrage ; une date incomplète (`../03/2026`) donne `DATE_INVALIDE`. */
  odsDate?: null | string;
};
export type UnattachedReason =
  "NoRequestChosen" | "RequestNotOpen" | "RequestMissing";
export type Conformity = "Conform" | "WithReserve";
export type ReserveResponse = {
  code: string;
  note: null | string;
};
export type DeliveryStatus = "Recorded" | "Cancelled";
export type DeliveryPhotoItem = {
  id: string;
  contentStatus: PhotoContentStatus;
  sizeBytes: number;
  takenAt: string;
};
export type DeliveryCommercialResponse = {
  /** Quantité livrée × prix propre, sinon quantité convertie × prix de la commande. */
  amount: number;
  /** Prix propre d'une unité de la livraison ; absent : celui de la commande s'applique. */
  unitPrice?: null | number;
};
export type DeliveryResponse = {
  id: string;
  siteId: string;
  clientId?: null | string;
  clientCreatedAt?: null | string;
  /** Numero `LIV-nnn`, donne par le serveur ; jamais reutilise, meme apres une annulation. */
  number: string;
  /** Demande liee ; `null` = non rattachee (voir `unattachedReason`). */
  requestId?: null | string;
  requestNumber?: null | string;
  unattachedReason?: null | UnattachedReason;
  supplierId?: null | string;
  supplierName?: null | string;
  freeSupplierName?: null | string;
  product: ProductRefResponse;
  /** Quantite recue, dans l'unite saisie. */
  quantity: Quantity;
  quantityInRequestUnit?: null | Quantity;
  deliveryDate: string;
  deliveryNoteNumber?: null | string;
  /** Ni n° de BL ni photo (badge « BL manquant »). Absent de la synchronisation (deduit de l'entite `photo`). */
  missingNote?: null | boolean;
  conformity: Conformity;
  reserve?: null | ReserveResponse;
  status: DeliveryStatus;
  cancelReason?: null | StatusReasonResponse;
  possibleDuplicateOf?: null | DuplicateRefResponse;
  /** Nombre de photos du bon. */
  photoCount: number;
  /** Photos du bon ; absentes sans `DeliveryPhotos.View` et de la synchronisation. */
  photos?: null | DeliveryPhotoItem[];
  commercial?: null | DeliveryCommercialResponse;
  /** Jeton de concurrence (entier decimal en chaine), a renvoyer a la correction. */
  version: string;
  createdAt: string;
  createdByName?: null | string;
  updatedAt?: null | string;
  updatedByName?: null | string;
};
export type PagedResultOfDeliveryResponse = {
  items: DeliveryResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type MaterialEventType =
  | "Created"
  | "Edited"
  | "Approved"
  | "QuantityAdjusted"
  | "Rejected"
  | "Cancelled"
  | "Ordered"
  | "OrderEdited"
  | "OrderCommercialEdited"
  | "OrderCancelled"
  | "DeliveryRegistered"
  | "DeliveryEdited"
  | "DeliveryCancelled"
  | "DeliveryAttached"
  | "StatusRecomputed"
  | "Settled"
  | "Received"
  | "Archived"
  | "Restored"
  | "ProductLinked"
  | "PhotoAdded"
  | "DeliveryPriceEdited"
  | "SubStatusChanged";
export type MaterialEventSource = "Api" | "Sync" | "System";
export type RequestHistoryItem = {
  id: string;
  type: MaterialEventType;
  fromStatus: null | RequestStatus;
  toStatus: null | RequestStatus;
  reasonCode: null | string;
  reasonNote: null | string;
  changes: null | FieldChange[];
  actorName: null | string;
  occurredAt: string;
  /** « Saisi le » du telephone pour une saisie hors ligne : information seulement. */
  deviceAt: null | string;
  source: MaterialEventSource;
};
export type DeliveryDetailResponse = {
  history?: RequestHistoryItem[];
  id?: string;
  siteId?: string;
  clientId?: null | string;
  clientCreatedAt?: null | string;
  /** Numero `LIV-nnn`, donne par le serveur ; jamais reutilise, meme apres une annulation. */
  number?: string;
  /** Demande liee ; `null` = non rattachee (voir `unattachedReason`). */
  requestId?: null | string;
  requestNumber?: null | string;
  unattachedReason?: null | UnattachedReason;
  supplierId?: null | string;
  supplierName?: null | string;
  freeSupplierName?: null | string;
  product?: ProductRefResponse;
  /** Quantite recue, dans l'unite saisie. */
  quantity?: Quantity;
  quantityInRequestUnit?: null | Quantity;
  deliveryDate?: string;
  deliveryNoteNumber?: null | string;
  /** Ni n° de BL ni photo (badge « BL manquant »). Absent de la synchronisation (deduit de l'entite `photo`). */
  missingNote?: null | boolean;
  conformity?: Conformity;
  reserve?: null | ReserveResponse;
  status?: DeliveryStatus;
  cancelReason?: null | StatusReasonResponse;
  possibleDuplicateOf?: null | DuplicateRefResponse;
  /** Nombre de photos du bon. */
  photoCount?: number;
  /** Photos du bon ; absentes sans `DeliveryPhotos.View` et de la synchronisation. */
  photos?: null | DeliveryPhotoItem[];
  commercial?: null | DeliveryCommercialResponse;
  /** Jeton de concurrence (entier decimal en chaine), a renvoyer a la correction. */
  version?: string;
  createdAt?: string;
  createdByName?: null | string;
  updatedAt?: null | string;
  updatedByName?: null | string;
};
export type CreateDeliveryRequest = {
  /** Identifiant généré par le téléphone : un renvoi donne 200 et la même livraison, sans nouveau numéro. */
  clientId?: null | string;
  /** Heure du téléphone (« saisi le ») : information seulement. */
  clientCreatedAt?: null | string;
  /** Demande livrée ; absente = livraison non rattachée. Une demande d'un autre chantier : 404. */
  requestId?: null | string;
  /** Fournisseur du catalogue (par défaut celui de la commande) ; exactement un de `supplierId` et `freeSupplierName`. */
  supplierId?: null | string;
  /** « Autre fournisseur » : nom libre de 3 à 100 caractères. */
  freeSupplierName?: null | string;
  /** Produit du catalogue ; sans demande seulement (avec une demande, c'est celui de la demande : un autre produit donne 422 `PRODUIT_DIFFERENT`). */
  productId?: null | string;
  freeProductName?: null | string;
  quantity: null | QuantityBody;
  /** Date de livraison complète, pas dans le futur (heure d'Algérie). */
  deliveryDate?: null | string;
  /** N° du bon de livraison (30 caractères au plus), mis en majuscules. */
  deliveryNoteNumber?: null | string;
  conformity?: null | Conformity;
  /** Motif de réserve, de la liste de `GET /settings/materials` ; `Other` impose une remarque. */
  reserveReasonCode?: null | string;
  reserveNote?: null | string;
  /** Prix d'une unité <b>de la livraison</b> en DZD, facultatif (2 décimales au plus) : il remplace celui de la commande. Demande
    `Prices.View` (403 sinon). */
  unitPrice?: null | number;
};
export type UpdateDeliveryRequest = {
  /** Version lue avec la livraison. */
  version: string;
  quantity?: null | QuantityBody;
  deliveryDate?: null | string;
  /** N° de BL ; une valeur déjà posée se remplace, elle ne s'efface pas. */
  deliveryNoteNumber?: null | string;
  conformity?: null | Conformity;
  reserveReasonCode?: null | string;
  reserveNote?: null | string;
  /** Prix d'une unité <b>de la livraison</b> en DZD, un prix déjà posé se remplace, il ne s'efface pas. Demande
    `Prices.View` (403 sinon). */
  unitPrice?: null | number;
};
export type AttachBody = {
  requestId: string;
};
export type ReasonBody = {
  reasonCode?: null | string;
  /** Remarque (200 caractères au plus), obligatoire pour `Other`. */
  reasonNote?: null | string;
};
export type PhotoResponse = {
  id: string;
  siteId: string;
  deliveryId: string;
  clientId: null | string;
  takenAt: string;
  contentType: string;
  sizeBytes: number;
  /** Etat du fichier d'une photo : les metadonnees existent (`Pending`), puis le binaire est envoye (`Uploaded`). */
  contentStatus: "Pending" | "Uploaded";
  uploadedAt: null | string;
  version: string;
  createdAt: string;
};
export type FollowUpCounters = {
  /** A valider : demandees. */
  toApprove: number;
  /** A commander : validees. */
  toOrder: number;
  /** Attendues : commandees et livrees partiellement. */
  expected: number;
  /** En retard : date de besoin depassee, ou commande attendue dont la date prevue est depassee. */
  late: number;
  /** A receptionner : livrees. */
  toReceive: number;
};
export type ToOrderTotalLine = {
  /** Produit du catalogue ; `null` pour un nom libre. */
  productId: null | string;
  name: string;
  total: Quantity;
  massEquivalent?: null | Quantity;
  /** Nombre de demandes comptees dans cette ligne. */
  requestCount: number;
};
export type FollowUpCommercialResponse = {
  orderedAmount: number;
  receivedValue: number;
};
export type FollowUpResponse = {
  counters: FollowUpCounters;
  toOrderTotals: ToOrderTotalLine[];
  commercial?: null | FollowUpCommercialResponse;
};
export type SiteMemberResponse = {
  userId: string;
  fullName: string;
  role: string;
  /** Date d'affectation (heure du serveur, UTC). */
  assignedAt: string;
};
export type ItemsResponseOfSiteMemberResponse = {
  items: SiteMemberResponse[];
};
export type PurchaseOrderLineResponse = {
  requestId: string;
  requestNumber: string;
};
export type PurchaseOrderResponse = {
  id: string;
  number: string;
  supplierId: string;
  supplierName: null | string;
  orderDate: string;
  lines: PurchaseOrderLineResponse[];
};
export type PurchaseOrderLineRequest = {
  requestId: string;
  /** Montant affiché à l'aperçu. S'il ne correspond plus au montant calculé, la ligne est refusée (`PRIX_MODIFIE`). */
  expectedAmount?: null | number;
  /** Prix propre à cette commande, par unité du prix de la fiche ; absent : celui de la fiche. Demande `Prices.View`. */
  unitPrice?: null | number;
};
export type CreatePurchaseOrderRequest = {
  /** Identifiant généré par le client : un renvoi des mêmes demandes donne 200 et le même bon. */
  clientId: string;
  /** Fournisseur du catalogue, actif (422 `FOURNISSEUR_INACTIF` sinon). */
  supplierId: string;
  /** Date de commande complète, pas dans le futur (heure d'Algérie). */
  orderDate?: null | string;
  /** Livraison prévue de toutes les demandes du bon, complète et pas avant la date de commande. */
  expectedDeliveryDate?: null | string;
  /** Référence externe (comptabilité, bon papier), 50 caractères au plus ; donnée commerciale. */
  purchaseOrderNumber?: null | string;
  /** Remarque (200 caractères au plus), visible du chantier : aucun prix. */
  note?: null | string;
  /** 1 à 50 demandes distinctes du chantier. */
  lines: PurchaseOrderLineRequest[];
};
export type PurchaseOrderDetailResponse = {
  id: string;
  number: string;
  orderDate: string;
  supplierId: string;
  supplierName: null | string;
  supplierPhone?: null | string;
  siteId: string;
  siteCode: string;
  siteName: string;
  siteNameAr?: null | string;
  lines: MaterialRequestResponse[];
  commercial?: null | PurchaseOrderCommercialResponse;
};
export type RequestGroupResponse = {
  id: string;
  number: string;
  note?: null | string;
  lines: MaterialRequestResponse[];
};
export type RequestLineBody = {
  /** Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`. */
  productId?: null | string;
  /** « Autre produit » : nom libre de 3 à 100 caractères. */
  freeProductName?: null | string;
  quantity: null | QuantityBody;
  /** Zone du chantier (facultative). */
  zoneId?: null | string;
  /** Date de besoin complète (« pour le »). */
  neededBy?: null | string;
  priority?: null | Priority;
  /** Usage ou remarque de la ligne (200 caractères au plus). */
  note?: null | string;
};
export type CreateRequestGroupRequest = {
  /** Identifiant généré par le client : un renvoi avec le même `clientId` donne 200 et la même demande. */
  clientId?: null | string;
  /** Heure de l'appareil à la saisie : information seulement. */
  clientCreatedAt?: null | string;
  /** Remarque générale de la demande (200 caractères au plus). */
  note?: null | string;
  /** 1 à 30 lignes. */
  lines: RequestLineBody[];
};
export type RequestDeliveryItem = {
  id: string;
  number: string;
  deliveryDate: string;
  quantity: Quantity;
  quantityInRequestUnit?: null | Quantity;
  status: DeliveryStatus;
  deliveryNoteNumber: null | string;
  conformity: Conformity;
  photoCount: number;
};
export type RequestLineSummary = {
  id: string;
  lineNumber: number;
  number: string;
  product: ProductRefResponse;
  quantity: Quantity;
  status: RequestStatus;
};
export type MaterialRequestDetailResponse = {
  history?: RequestHistoryItem[];
  /** Livraisons de la demande, annulees comprises ; absentes de la synchronisation (l'entite `delivery` les porte). */
  deliveries?: null | RequestDeliveryItem[];
  /** Toutes les lignes de la demande, celle-ci comprise, dans leur ordre ; absentes de la synchronisation. */
  lines?: null | RequestLineSummary[];
  id?: string;
  siteId?: string;
  /** Code du chantier (liste transversale et REST) ; absent de la synchronisation. */
  siteCode?: null | string;
  /** Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`. */
  clientId?: null | string;
  clientCreatedAt?: null | string;
  /** Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite. */
  number?: string;
  /** En-tete de la demande, partage par ses lignes. */
  groupId?: string;
  /** Rang de la ligne dans la demande, a partir de 1. */
  lineNumber?: number;
  /** Nombre de lignes de la demande ; absent de la synchronisation (il serait perime). */
  lineCount?: null | number;
  /** Remarque generale de la demande. */
  groupNote?: null | string;
  /** Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente. */
  groupClientId?: null | string;
  /** Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation. */
  groupStatuses?: null | RequestStatusCount[];
  product?: ProductRefResponse;
  /** Quantite demandee et son unite. */
  quantity?: Quantity;
  zoneId?: null | string;
  /** Date de besoin (« pour le »), date complete sans fuseau. */
  neededBy?: string;
  priority?: Priority;
  note?: null | string;
  status?: RequestStatus;
  subStatus?: null | RequestSubStatusRef;
  statusReason?: null | StatusReasonResponse;
  receivedQuantity?: null | Quantity;
  remainingQuantity?: null | Quantity;
  variance?: null | VarianceResponse;
  /** Manque definitif accepte (« solde »). */
  isSettled?: boolean;
  /** Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon. */
  overdueDays?: number;
  possibleDuplicateOf?: null | DuplicateRefResponse;
  order?: null | OrderResponse;
  /** Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »). */
  hasDeliveryWithoutOrder?: boolean;
  requestedById?: string;
  requestedByName?: null | string;
  archivedAt?: null | string;
  archivedByName?: null | string;
  /** Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification. */
  version?: string;
  createdAt?: string;
  createdByName?: null | string;
  updatedAt?: null | string;
  updatedByName?: null | string;
};
export type CreateRequestRequest = {
  /** Identifiant généré par le téléphone : un renvoi avec le même `clientId` donne 200 et la même demande, sans nouveau numéro. */
  clientId?: null | string;
  /** Heure du téléphone à la saisie (« saisi le ») : information seulement, jamais utilisée pour trier ou décider. */
  clientCreatedAt?: null | string;
  /** Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`. */
  productId?: null | string;
  /** « Autre produit » : nom libre de 3 à 100 caractères. */
  freeProductName?: null | string;
  quantity: null | QuantityBody;
  /** Zone du chantier (facultative) ; 422 `ZONE_HORS_CHANTIER` si elle appartient à un autre chantier. */
  zoneId?: null | string;
  /** Date de besoin complète (« pour le ») ; une date passée est acceptée (avertissement côté client). */
  neededBy?: null | string;
  priority?: null | Priority;
  /** Usage ou remarque (200 caractères au plus). */
  note?: null | string;
};
export type BatchItemResult = {
  requestId: string;
  outcome: string;
  code?: null | string;
};
export type BatchResponse = {
  results: BatchItemResult[];
};
export type RequestIdsBody = {
  requestIds: string[];
};
export type UpdateRequestRequest = {
  /** Version lue avec la demande. */
  version: string;
  /** Produit du catalogue ; écarte le nom libre. Verrouillé après la validation (422 `DEMANDE_VERROUILLEE`). */
  productId?: null | string;
  /** Nom libre ; écarte le produit du catalogue. Verrouillé après la validation. */
  freeProductName?: null | string;
  quantity?: null | QuantityBody;
  /** Zone. Verrouillée après la validation. */
  zoneId?: null | string;
  /** Date de besoin : modifiable jusqu'à la livraison (droit `Requests.UpdateAny` après la validation). */
  neededBy?: null | string;
  priority?: null | Priority;
  /** Remarque ; une chaîne vide l'efface. */
  note?: null | string;
};
export type ApproveBody = {
  quantity?: null | QuantityBody;
};
export type LinkProductBody = {
  productId: string;
};
export type CreateOrderRequest = {
  /** Identifiant généré par le client : un renvoi donne 200 et la même commande, sans nouvel effet. */
  clientId?: null | string;
  /** Fournisseur du catalogue, actif (422 `FOURNISSEUR_INACTIF` sinon). */
  supplierId: string;
  /** Date de commande complète, pas dans le futur (heure d'Algérie). */
  orderDate?: null | string;
  /** Livraison prévue, complète et pas avant la date de commande. Au-delà de la date de besoin : avertissement (`plannedAfterNeedDays`), jamais un blocage. */
  expectedDeliveryDate?: null | string;
  /** Prix propre à cette commande, par unité du prix de la fiche, supérieur à 0 ; absent : celui de la fiche. Demande `Prices.View`. */
  unitPrice?: null | number;
  /** N° du bon de commande (50 caractères au plus). */
  purchaseOrderNumber?: null | string;
  /** Remarque (200 caractères au plus). */
  note?: null | string;
};
export type UpdateOrderRequest = {
  /** Version de la commande, lue dans `order.version`. */
  version: string;
  supplierId?: null | string;
  expectedDeliveryDate?: null | string;
  /** Nouveau prix de cette commande : recalcule son montant et celui de ses livraisons (historique sensible). Demande `Prices.View`. */
  unitPrice?: null | number;
  purchaseOrderNumber?: null | string;
  note?: null | string;
};
export type ReceiveBody = {
  /** Remarque facultative (200 caractères au plus). */
  note?: null | string;
};
export type SetSubStatusBody = {
  subStatusId?: null | string;
};
export type WorkTaskHistory = {
  fromStatus: null | WorkTaskStatus;
  toStatus: WorkTaskStatus;
  progress: null | number;
  reason: null | string;
  byName: null | string;
  at: string;
};
export type WorkTaskResponse = {
  id: string;
  siteId: string;
  clientId: null | string;
  /** Numéro du chantier (`T-001`). */
  number: string;
  zone: WorkTaskZone;
  tierId: string;
  workerName: string;
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  /** Quantité à réaliser ou réalisée, avec son unité. */
  quantity: Quantity;
  plannedDate: string;
  /** Date de fin réelle. */
  completedOn: null | string;
  status: WorkTaskStatus;
  /** Avancement en % (0 à 100). */
  progress: number;
  /** La tâche est sur une fiche de paie : elle ne se modifie ni ne s'annule. */
  inPayslip: boolean;
  /** Part déjà payée, en % ; 100 : la tâche est payée. */
  paidPercent: number;
  note: null | string;
  cancelReason: null | string;
  history: WorkTaskHistory[];
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type PagedResultOfWorkTaskResponse = {
  items: WorkTaskResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type ItemsResponseOfWorkTaskResponse = {
  items: WorkTaskResponse[];
};
export type WorkTaskLineBody = {
  /** Identifiant généré par le client : le même envoi répété ne crée pas une seconde tâche. */
  clientId?: null | string;
  /** Zone du chantier. */
  zoneId: string;
  /** Quantité, supérieure à 0, 3 décimales au plus. */
  quantity: number;
};
export type CreateWorkTasksRequest = {
  /** Personne, affectée au chantier. */
  tierId: string;
  /** Métier de la tâche, parmi ceux de la personne. */
  tradeId: string;
  unit: null | MeasureUnit;
  /** Date prévue (complète). */
  plannedDate: null | string;
  /** Date de fin, si le travail est déjà fait ; jamais dans le futur. */
  completedOn?: null | string;
  /** Remarque. */
  note?: null | string;
  /** Une ligne par zone (1 à 100). */
  lines: WorkTaskLineBody[];
};
export type UpdateWorkTaskRequest = {
  /** Version lue avec la tâche ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Zone. */
  zoneId: string;
  /** Personne. */
  tierId: string;
  /** Métier. */
  tradeId: string;
  /** Quantité. */
  quantity: number;
  unit: null | MeasureUnit;
  /** Date prévue. */
  plannedDate: null | string;
  /** Date de fin (tâche terminée seulement) ; absente : inchangée. */
  completedOn?: null | string;
  /** Remarque. */
  note?: null | string;
};
export type CancelTaskBody = {
  /** Motif obligatoire. */
  reason: string;
};
export type CompleteTaskBody = {
  /** Date de fin réelle, jamais dans le futur. */
  completedOn: null | string;
};
export type TaskProgressBody = {
  /** Pourcentage réalisé, de 0 à 100. */
  progress: number;
};
export type TierTradeResponse = {
  tradeId: string;
  nameFr: string;
  nameAr: null | string;
};
export type SiteTierResponse = {
  tierId: string;
  fullName: string;
  phone?: null | string;
  trades: TierTradeResponse[];
  isActive: boolean;
  assignedAt: string;
};
export type ItemsResponseOfSiteTierResponse = {
  items: SiteTierResponse[];
};
export type WorkReportLine = {
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  /** Terminé, réception comprise. */
  quantity: Quantity;
  /** Dont réceptionné. */
  acceptedQuantity: Quantity;
  taskCount: number;
  zoneCount: number;
};
export type WorkReportWorker = {
  tierId: string;
  fullName: string;
  taskCount: number;
  zoneCount: number;
  lines: WorkReportLine[];
  totals: Quantity[];
};
export type WorkReportResponse = {
  siteId: string;
  /** Mois demandé (`AAAA-MM`) ; `null` = tout le chantier. */
  month: null | string;
  workers: WorkReportWorker[];
  totals: Quantity[];
};
export type ZoneWorkerResponse = {
  zoneId: string;
  taskId: string;
  taskNumber: string;
  tierId: string;
  workerName: string;
  tradeId: string;
  tradeNameFr: string;
  tradeNameAr: null | string;
  quantity: Quantity;
  status: WorkTaskStatus;
  progress: number;
};
export type ItemsResponseOfZoneWorkerResponse = {
  items: ZoneWorkerResponse[];
};
export type ZoneResponse = {
  id: string;
  siteId: string;
  /** Identifiant généré par le téléphone qui a créé la zone (création hors ligne), sinon `null`. */
  clientId: null | string;
  /** « Saisi le » du téléphone : information seulement, jamais utilisée pour trier ou décider. */
  clientCreatedAt: null | string;
  /** Zone qui contient celle-ci (bloc, étage, appartement...) ; absent pour une zone de premier niveau. */
  parentId: null | string;
  /** Bloc, par exemple `Bloc 01`. */
  block: string;
  /** Cote en mètres, 2 décimales (affichage signé côté client : −1,90 ; ±0,00 ; +3,40). */
  elevation: null | number;
  /** Type de local. */
  roomType: null | string;
  /** Numéro du local (classe 02). */
  roomNumber: null | number;
  /** Libellé libre, seulement si le type est `Other`. */
  roomLabel: null | string;
  /** Superficie en m². */
  area: null | number;
  /** Date d'archivage ; une zone archivée n'est plus proposée à la saisie. */
  archivedAt: null | string;
  /** Nom de la personne qui a archivé. */
  archivedByName: null | string;
  /** Jeton de concurrence (entier décimal en chaîne), à renvoyer à la modification. */
  version: string;
  /** Création (heure du serveur, UTC). */
  createdAt: string;
  /** Nom du créateur. */
  createdByName: null | string;
  /** Dernière modification (heure du serveur, UTC). */
  updatedAt: null | string;
  /** Nom de la dernière personne ayant modifié. */
  updatedByName: null | string;
};
export type CursorPageOfZoneResponse = {
  items: ZoneResponse[];
  nextCursor: null | string;
};
export type CreateZoneRequest = {
  /** Identifiant généré par le téléphone : un renvoi avec le même `clientId` donne 200 et la même zone. */
  clientId?: null | string;
  /** Heure du téléphone à la saisie (« saisi le ») : information seulement, jamais utilisée pour trier ou décider. */
  clientCreatedAt?: null | string;
  /** Bloc du chantier (obligatoire). */
  block: string;
  /** Cote en mètres, 2 décimales, de -20,00 à +60,00 (paramétrable). */
  elevation?: null | number;
  /** Type de local (classe, couloir, cantine...). */
  roomType?: null | string;
  /** Numéro du local (1 à 999) ; exige un type de local. */
  roomNumber?: null | number;
  /** Libellé libre, seulement si `roomType = Other`. */
  roomLabel?: null | string;
  /** Superficie en m² (facultative), 2 décimales au maximum. */
  area?: null | number;
};
export type ZoneStructureResult = {
  zones: ZoneResponse[];
  created: boolean;
};
export type ZoneLevelRequest = {
  /** Type de local de ce niveau (Floor, Apartment, Bedroom, ou un type du catalogue). */
  roomType: string;
  /** Nombre de zones créées dans chaque zone du niveau précédent (1 à 200). */
  count?: number;
  /** Numéro de la première zone (1 par défaut). */
  startNumber?: null | number;
  /** Superficie en m² de chaque zone du niveau (facultative), 2 décimales au maximum. */
  area?: null | number;
  /** Cote en mètres de la première zone ; sans elle, les zones reprennent la cote de leur parent. */
  elevationStart?: null | number;
  /** Écart de cote entre deux zones successives (hauteur d'étage), en mètres. Le serveur fait le calcul. */
  elevationStep?: null | number;
  /** Vrai : ce niveau est créé au même niveau que le précédent, dans les mêmes zones parentes (par exemple un couloir à côté des
    chambres d'un appartement). Faux (défaut) : il est créé à l'intérieur de chaque zone du niveau précédent. Interdit sur le premier niveau. */
  sameLevelAsPrevious?: null | boolean;
};
export type CreateZoneStructureRequest = {
  /** Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recrée rien. */
  clientId?: null | string;
  /** Zone qui reçoit la structure ; sans elle, le bloc `block` la reçoit (il est créé s'il n'existe pas). */
  parentId?: null | string;
  /** Bloc, obligatoire sans `parentId`. */
  block?: null | string;
  /** Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur). */
  levels: ZoneLevelRequest[];
};
export type UpdateZoneRequest = {
  /** Version lue avec la zone ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Bloc du chantier (obligatoire). */
  block: string;
  /** Cote en mètres, 2 décimales, de -20,00 à +60,00 (paramétrable). */
  elevation?: null | number;
  /** Type de local (classe, couloir, cantine...). */
  roomType?: null | string;
  /** Numéro du local (1 à 999) ; exige un type de local. */
  roomNumber?: null | number;
  /** Libellé libre, seulement si `roomType = Other`. */
  roomLabel?: null | string;
  /** Superficie en m² (facultative), 2 décimales au maximum. */
  area?: null | number;
};
export type DuplicateZoneRequest = {
  /** Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recopie rien. */
  clientId?: null | string;
  /** Nom de la copie d'un bloc (zone de premier niveau) ; ignoré pour une sous-zone, qui reste dans son bloc. */
  block?: null | string;
  /** Nombre de copies d'une sous-zone, numérotées à la suite (1 par défaut, 50 au plus). */
  count?: null | number;
  /** Cote en mètres de la copie (et de ses sous-zones qui avaient la même cote que l'original). */
  elevation?: null | number;
};
export type SupplierResponse = {
  id: string;
  name: string;
  /** Téléphone au format algérien (`0550 00 00 21`) ; donnée sensible. */
  phone?: null | string;
  /** Produits fournis (liste indicative). */
  productIds: string[];
  isActive: boolean;
  deactivatedAt: null | string;
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type PagedResultOfSupplierResponse = {
  items: SupplierResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type CreateSupplierRequest = {
  /** Nom du fournisseur (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  name: string;
  /** Téléphone au format algérien (05, 06 ou 07 suivi de 8 chiffres, espaces facultatifs). */
  phone?: null | string;
  /** Produits fournis (identifiants du catalogue), liste indicative. */
  productIds?: null | string[];
};
export type UpdateSupplierRequest = {
  /** Version lue avec le fournisseur ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom du fournisseur (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  name: string;
  /** Téléphone au format algérien (05, 06 ou 07 suivi de 8 chiffres, espaces facultatifs). */
  phone?: null | string;
  /** Produits fournis (identifiants du catalogue), liste indicative. */
  productIds?: null | string[];
};
export type SyncChange = {
  /** `site`, `zone` ou `member` ; un client ignore une entité qu'il ne connaît pas. */
  entity: string;
  /** Identifiant de la ligne. */
  id: string;
  /** Chantier de la ligne (pour un chantier : son propre identifiant) ; `null` pour une entité globale (`product`, `supplier`). */
  siteId: null | string;
  /** Version serveur (entier décimal en chaîne) : n'appliquer la ligne que si elle est plus grande que celle déjà connue. */
  version: string;
  /** Ressource de la ligne, selon `entity` : `SiteResponse` (site), `ZoneResponse` (zone), `SyncMemberData` (member), `ProductResponse` (product), `SupplierSyncData` (supplier, sans téléphone), `RequestSyncData` (request, sans champ commercial), `DeliverySyncData` (delivery, sans montant ni photos) ou `PhotoResponse` (photo, métadonnées seulement). */
  data: object;
};
export type SyncDeletion = {
  /** `site`, `zone` ou `member`. */
  entity: string;
  /** Identifiant de la ligne supprimée. */
  id: string;
  /** Chantier de la ligne ; `null` pour une entité globale. */
  siteId: null | string;
  /** Version serveur de la suppression. */
  version: string;
};
export type SyncPullResponse = {
  /** Lignes créées ou modifiées, par version croissante. */
  changes: SyncChange[];
  /** Pierres tombales. */
  deleted: SyncDeletion[];
  /** Curseur à renvoyer au prochain appel (donné par le serveur, jamais l'horloge du téléphone). */
  cursor: string;
  /** Vrai s'il reste des changements : rappeler tout de suite avec ce curseur. */
  hasMore: boolean;
  /** Absent (faux) sauf signal additif (R3-05) : des demandes ou livraisons ont change depuis ce curseur mais sont sorties de la fenetre de synchronisation
    (`Sync:ClosedRetentionDays`, 60 jours) : le telephone en garde peut-etre une version perimee (une demande close qu'il croit ouverte) et ne la recevra jamais (aucune pierre tombale).
    Le client vide alors ses donnees de synchronisation (hors file d'envoi) et recommence a `since` vide, en ignorant ce signal jusqu'a la fin de ce pull complet
    (un pull depuis zero le voit forcement). Les autres champs de la page restent valides : un client qui ignore le signal continue de se synchroniser. */
  resetRequired?: boolean;
};
export type SyncPushResult = {
  /** Identifiant de l'opération côté téléphone. */
  clientId: string;
  /** `applied`, `duplicate`, `conflict`, `rejected` ou `retry`. */
  status: string;
  /** Ressource créée ou déjà existante (`applied`, `duplicate`). */
  resource?: null | object;
  /** État du serveur (`conflict`). */
  current?: null | object;
  /** Code d'erreur du catalogue (`rejected`) : `INTROUVABLE`, `INTERDIT`, `CHANTIER_ARCHIVE`, `VALIDATION`, `ZONE_EXISTANTE`, `ENTITE_NON_SYNCHRONISABLE`. */
  code?: null | string;
  /** Vrai si une ressource identique, créée par un autre téléphone, a été retenue : y rattacher les saisies, sans erreur affichée. */
  merged?: null | boolean;
  /** Détail par champ (`rejected` avec `VALIDATION`). */
  errors?:
    | {
        [key: string]: string[];
      }
    | {
        [key: string]: string[];
      };
  /** Champs en désaccord (`conflict` avec `CONFLIT_VERSION`) : la valeur saisie et celle du serveur diffèrent de la valeur de départ. */
  conflictFields?: null | string[];
};
export type SyncPushResponse = {
  results: SyncPushResult[];
};
export type SyncPushOperation = {
  /** Identifiant généré par le téléphone : rend l'envoi idempotent (un renvoi donne `duplicate`). */
  clientId: string;
  /** Entité visée (`zone` au socle) ; une autre entité reçoit `rejected` `ENTITE_NON_SYNCHRONISABLE`. */
  entity: string;
  /** `create`, `update` ou `transition` (au socle : `create` d'une zone). */
  operation: string;
  /** Chantier visé. */
  siteId?: null | string;
  /** Contenu de l'opération : les champs de la ressource (pour une zone : `block`, `elevation`, `roomType`, `roomNumber`, `roomLabel`, `clientCreatedAt`). */
  payload?: null | object;
  /** Version serveur lue par le téléphone (modifications) ; inutilisée pour une création. */
  baseVersion?: null | string;
};
export type SyncPushRequest = {
  /** Opérations dans l'ordre de saisie ; les résultats reviennent dans le même ordre. */
  operations: SyncPushOperation[];
};
export type TierResponse = {
  id: string;
  fullName: string;
  /** Téléphone au format algérien ; donnée personnelle. */
  phone?: null | string;
  address: null | string;
  wilaya: null | string;
  commune: null | string;
  note: null | string;
  /** Métiers de la personne (au moins un). */
  trades: TierTradeResponse[];
  isActive: boolean;
  deactivatedAt: null | string;
  version: string;
  createdAt: string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type PagedResultOfTierResponse = {
  items: TierResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type CreateTierRequest = {
  /** Identifiant généré par le client : le même envoi répété ne crée qu'une personne. */
  clientId?: null | string;
  /** Nom complet. */
  fullName: string;
  /** Téléphone au format algérien (facultatif). */
  phone?: null | string;
  /** Wilaya (facultative ; obligatoire si une commune est donnée). */
  wilaya?: null | string;
  /** Commune (facultative). */
  commune?: null | string;
  /** Rue, cité ou lieu-dit (facultatif). */
  address?: null | string;
  /** Remarque (facultative). */
  note?: null | string;
  /** Métiers de la personne : au moins un. */
  tradeIds: string[];
};
export type UpdateTierRequest = {
  /** Version lue avec la personne ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom complet. */
  fullName: string;
  /** Téléphone au format algérien (facultatif). */
  phone?: null | string;
  /** Wilaya (facultative ; obligatoire si une commune est donnée). */
  wilaya?: null | string;
  /** Commune (facultative). */
  commune?: null | string;
  /** Rue, cité ou lieu-dit (facultatif). */
  address?: null | string;
  /** Remarque (facultative). */
  note?: null | string;
  /** Métiers de la personne : au moins un. */
  tradeIds: string[];
};
export type TradeResponse = {
  id: string;
  nameFr: string;
  nameAr: null | string;
  isActive: boolean;
  version: string;
};
export type ItemsResponseOfTradeResponse = {
  items: TradeResponse[];
};
export type CreateTradeRequest = {
  /** Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type UpdateTradeRequest = {
  /** Version lue avec le métier ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus). */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
};
export type UnitResponse = {
  id: string;
  /** Code du contrat (`m2`, `t`...) ; ne change jamais. */
  code: string;
  nameFr: string;
  nameAr: null | string;
  /** Symbole à côté d'une quantité (`m²`, `T`). */
  symbolFr: string;
  symbolAr: null | string;
  isActive: boolean;
  version: string;
};
export type ItemsResponseOfUnitResponse = {
  items: UnitResponse[];
};
export type UpdateUnitRequest = {
  /** Version lue avec l'unité ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom en français. */
  nameFr: string;
  /** Nom en arabe (facultatif). */
  nameAr?: null | string;
  /** Symbole affiché à côté d'une quantité. */
  symbolFr: string;
  /** Symbole en arabe (facultatif). */
  symbolAr?: null | string;
};
export type UserResponse = {
  id: string;
  userName: string;
  fullName: string;
  role: string;
  language: string;
  /** Téléphone du compte ; donnée personnelle. */
  phone?: null | string;
  isActive: boolean;
  deactivatedAt: null | string;
  mustChangePassword: boolean;
  version: string;
  createdAt: null | string;
  createdByName: null | string;
  updatedAt: null | string;
  updatedByName: null | string;
};
export type PagedResultOfUserResponse = {
  items: UserResponse[];
  page: number;
  pageSize: number;
  totalCount: number;
};
export type UserCredentialsResponse = {
  user: UserResponse;
  temporaryPassword: string;
};
export type CreateUserRequest = {
  /** Identifiant de connexion (unique, 3 à 64 caractères sans accent). */
  userName: string;
  /** Nom complet affiché. */
  fullName: string;
  /** Nom du rôle ; aucune valeur par défaut. */
  roleName: string;
  /** `fr` ou `ar`. */
  language: string;
  /** Téléphone au format algérien (facultatif). */
  phone?: null | string;
};
export type UpdateUserRequest = {
  /** Version lue avec le compte ; une version périmée donne 409 `CONFLIT_VERSION`. */
  version: string;
  /** Nom complet affiché. */
  fullName: string;
  /** Nom du rôle. */
  roleName: string;
  /** `fr` ou `ar`. */
  language: string;
  /** Téléphone ; ignoré sans la permission `UserPhone.View`. */
  phone?: null | string;
};
export const {
  useAttendanceMonthQuery,
  useLazyAttendanceMonthQuery,
  useAttendanceDeleteMutation,
  useAttendanceSetMutation,
  useAuthChangePasswordMutation,
  useAuthLoginMutation,
  useAuthLogoutMutation,
  useAuthMeQuery,
  useLazyAuthMeQuery,
  useAuthUpdateLanguageMutation,
  useAuthRefreshMutation,
  useCashAdvancesForCashQuery,
  useLazyCashAdvancesForCashQuery,
  useCashBoxesOpenMutation,
  useCashBoxesEligibleHoldersQuery,
  useLazyCashBoxesEligibleHoldersQuery,
  useCashBoxesFiltersQuery,
  useLazyCashBoxesFiltersQuery,
  useCashBoxesMineQuery,
  useLazyCashBoxesMineQuery,
  useCashBoxesGetQuery,
  useLazyCashBoxesGetQuery,
  useCashBoxesCloseMutation,
  useCashExpensesCreateMutation,
  useCashExpensesGetQuery,
  useLazyCashExpensesGetQuery,
  useCashExpensesUpdateMutation,
  useCashControlApproveMutation,
  useCashExpensesCancelMutation,
  useCashExpensesMoveMutation,
  useCashPhotosCreateMutation,
  useCashPhotosDeleteMutation,
  useCashControlRejectMutation,
  useCashControlRequestInfoMutation,
  useCashExpensesResubmitMutation,
  useCashControlUndoReviewMutation,
  useCashFundingsCreateMutation,
  useCashFundingsCancelMutation,
  useCashFundingsConfirmMutation,
  useCashFundingsDisputeMutation,
  useCashBoxesLedgerQuery,
  useLazyCashBoxesLedgerQuery,
  useCashReturnsCreateMutation,
  useCashReturnsCreateObservedMutation,
  useCashReturnsCancelMutation,
  useCashReturnsConfirmMutation,
  useCashReturnsDisputeMutation,
  useCashBoxesSetThresholdMutation,
  useCashCategoriesListQuery,
  useLazyCashCategoriesListQuery,
  useCashCategoriesCreateMutation,
  useCashCategoriesUpdateMutation,
  useCashCategoriesActivateMutation,
  useCashCategoriesDeactivateMutation,
  useCashControlListQuery,
  useLazyCashControlListQuery,
  useCashControlApproveBatchMutation,
  useCashExpenseChecksCheckQuery,
  useLazyCashExpenseChecksCheckQuery,
  useCashHoldersListQuery,
  useLazyCashHoldersListQuery,
  useCashPhotosDownloadQuery,
  useLazyCashPhotosDownloadQuery,
  useCashPhotosUploadMutation,
  useOrderSuggestionsPricesQuery,
  useLazyOrderSuggestionsPricesQuery,
  useOrderSuggestionsLastSuppliersQuery,
  useLazyOrderSuggestionsLastSuppliersQuery,
  usePayrollMonthQuery,
  useLazyPayrollMonthQuery,
  usePayrollBonusMutation,
  useCashAdvancesForPayrollQuery,
  useLazyCashAdvancesForPayrollQuery,
  usePayrollExportQuery,
  useLazyPayrollExportQuery,
  usePayrollGenerateMutation,
  usePayrollCreateMutation,
  usePayrollDeleteMutation,
  usePayrollGetQuery,
  useLazyPayrollGetQuery,
  usePayrollUpdateMutation,
  usePayrollPayMutation,
  useUnitRatesListQuery,
  useLazyUnitRatesListQuery,
  useUnitRatesCreateMutation,
  useUnitRatesDeleteMutation,
  useUnitRatesUpdateMutation,
  usePayrollGetSettingsQuery,
  useLazyPayrollGetSettingsQuery,
  usePayrollSetSettingsMutation,
  usePayrollHistoryQuery,
  useLazyPayrollHistoryQuery,
  usePayrollTasksQuery,
  useLazyPayrollTasksQuery,
  useProductsListQuery,
  useLazyProductsListQuery,
  useProductsCreateMutation,
  useProductsGetQuery,
  useLazyProductsGetQuery,
  useProductsUpdateMutation,
  useProductsActivateMutation,
  useProductsDeactivateMutation,
  useReferenceWilayasQuery,
  useLazyReferenceWilayasQuery,
  useReferenceCommunesQuery,
  useLazyReferenceCommunesQuery,
  useRequestStatusesGetQuery,
  useLazyRequestStatusesGetQuery,
  useRequestStatusesCreateMutation,
  useRequestStatusesDeleteMutation,
  useRequestStatusesUpdateMutation,
  useRequestStatusesActivateMutation,
  useRequestStatusesDeactivateMutation,
  useRequestStatusesSaveSettingMutation,
  useRequestTemplatesListQuery,
  useLazyRequestTemplatesListQuery,
  useRequestTemplatesCreateMutation,
  useRequestTemplatesDeleteMutation,
  useCrossSiteRequestsListQuery,
  useLazyCrossSiteRequestsListQuery,
  useRolesListQuery,
  useLazyRolesListQuery,
  useRolesCreateMutation,
  useRolesPermissionsQuery,
  useLazyRolesPermissionsQuery,
  useRolesUpdateMutation,
  useRoomTypesListQuery,
  useLazyRoomTypesListQuery,
  useRoomTypesCreateMutation,
  useRoomTypesDeleteMutation,
  useRoomTypesUpdateMutation,
  useRoomTypesActivateMutation,
  useRoomTypesDeactivateMutation,
  useCashSettingsGetQuery,
  useLazyCashSettingsGetQuery,
  useMaterialSettingsGetQuery,
  useLazyMaterialSettingsGetQuery,
  useSiteTypesListQuery,
  useLazySiteTypesListQuery,
  useSiteTypesCreateMutation,
  useSiteTypesDeleteMutation,
  useSiteTypesUpdateMutation,
  useSiteTypesActivateMutation,
  useSiteTypesDeactivateMutation,
  useSitesListQuery,
  useLazySitesListQuery,
  useSitesCreateMutation,
  useSitesSuggestCodeQuery,
  useLazySitesSuggestCodeQuery,
  useSitesGetQuery,
  useLazySitesGetQuery,
  useSitesUpdateMutation,
  useSitesArchiveMutation,
  useDeliveriesListQuery,
  useLazyDeliveriesListQuery,
  useDeliveriesCreateMutation,
  useDeliveriesGetQuery,
  useLazyDeliveriesGetQuery,
  useDeliveriesUpdateMutation,
  useDeliveriesAttachMutation,
  useDeliveriesCancelMutation,
  usePhotosCreateMutation,
  useFollowUpGetQuery,
  useLazyFollowUpGetQuery,
  useSiteMembersListQuery,
  useLazySiteMembersListQuery,
  useSiteMembersRemoveMutation,
  useSiteMembersAssignMutation,
  usePhotosDownloadQuery,
  useLazyPhotosDownloadQuery,
  usePhotosUploadMutation,
  usePurchaseOrdersCreateMutation,
  usePurchaseOrdersGetQuery,
  useLazyPurchaseOrdersGetQuery,
  useRequestGroupsCreateMutation,
  useRequestsListQuery,
  useLazyRequestsListQuery,
  useRequestsCreateMutation,
  useRequestsApproveBatchMutation,
  useRequestsArchiveBatchMutation,
  useRequestsGetQuery,
  useLazyRequestsGetQuery,
  useRequestsUpdateMutation,
  useRequestsApproveMutation,
  useRequestsArchiveMutation,
  useRequestsCancelMutation,
  useRequestsLinkProductMutation,
  useOrdersCreateMutation,
  useOrdersUpdateMutation,
  useOrdersCancelMutation,
  useRequestsReceiveMutation,
  useRequestsRejectMutation,
  useRequestsRestoreMutation,
  useRequestsSettleMutation,
  useRequestsSetSubStatusMutation,
  useSitesRestoreMutation,
  useWorkTasksListQuery,
  useLazyWorkTasksListQuery,
  useWorkTasksCreateMutation,
  useWorkTasksUpdateMutation,
  useWorkTasksAcceptMutation,
  useWorkTasksCancelMutation,
  useWorkTasksCompleteMutation,
  useWorkTasksProgressMutation,
  useWorkTasksStartMutation,
  useSiteTiersListQuery,
  useLazySiteTiersListQuery,
  useSiteTiersRemoveMutation,
  useSiteTiersAssignMutation,
  useWorkTasksReportQuery,
  useLazyWorkTasksReportQuery,
  useWorkTasksZoneWorkersQuery,
  useLazyWorkTasksZoneWorkersQuery,
  useZonesListQuery,
  useLazyZonesListQuery,
  useZonesCreateMutation,
  useZonesCreateStructureMutation,
  useZonesDeleteMutation,
  useZonesGetQuery,
  useLazyZonesGetQuery,
  useZonesUpdateMutation,
  useZonesArchiveMutation,
  useZonesDuplicateMutation,
  useZonesRestoreMutation,
  useSuppliersListQuery,
  useLazySuppliersListQuery,
  useSuppliersCreateMutation,
  useSuppliersGetQuery,
  useLazySuppliersGetQuery,
  useSuppliersUpdateMutation,
  useSuppliersActivateMutation,
  useSuppliersDeactivateMutation,
  useSyncChangesQuery,
  useLazySyncChangesQuery,
  useSyncPushMutation,
  useTiersListQuery,
  useLazyTiersListQuery,
  useTiersCreateMutation,
  useTiersGetQuery,
  useLazyTiersGetQuery,
  useTiersUpdateMutation,
  useTiersActivateMutation,
  useTiersDeactivateMutation,
  useTradesListQuery,
  useLazyTradesListQuery,
  useTradesCreateMutation,
  useTradesUpdateMutation,
  useTradesActivateMutation,
  useTradesDeactivateMutation,
  useUnitsListQuery,
  useLazyUnitsListQuery,
  useUnitsUpdateMutation,
  useUnitsActivateMutation,
  useUnitsDeactivateMutation,
  useUsersListQuery,
  useLazyUsersListQuery,
  useUsersCreateMutation,
  useUsersGetQuery,
  useLazyUsersGetQuery,
  useUsersUpdateMutation,
  useUsersActivateMutation,
  useUsersDeactivateMutation,
  useUsersResetPasswordMutation,
} = injectedRtkApi;
