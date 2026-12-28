#include "helpers.h"
#include <CUnit/Basic.h>
#include <CUnit/CUnit.h>
#include <stddef.h>

static void test_add(void) {
    CU_ASSERT_EQUAL(add(2, 3), 5);
    CU_ASSERT_EQUAL(add(-1, 1), 0);
    CU_ASSERT_EQUAL(add(-5, -7), -12);
}

static void test_print_msg(void) {
    print_msg("Test output");
    CU_PASS("print_msg executed without crashing");
}

int main(void) {
    if (CU_initialize_registry() != CUE_SUCCESS) {
        return (int)CU_get_error();
    }

    CU_pSuite suite = CU_add_suite("Helpers_Suite", NULL, NULL);
    if (suite == NULL) {
        CU_cleanup_registry();
        return (int)CU_get_error();
    }

    if (CU_add_test(suite, "test of add()", test_add) == NULL ||
        CU_add_test(suite, "test of print_msg()", test_print_msg) == NULL) {
        CU_cleanup_registry();
        return (int)CU_get_error();
    }

    CU_basic_set_mode(CU_BRM_VERBOSE);
    CU_basic_run_tests();

    unsigned int failures = CU_get_number_of_failures();
    CU_cleanup_registry();

    return (failures > 0) ? 1 : 0;
}
