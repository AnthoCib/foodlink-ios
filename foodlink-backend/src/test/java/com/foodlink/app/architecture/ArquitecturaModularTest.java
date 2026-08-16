package com.foodlink.app.architecture;

import com.tngtech.archunit.core.importer.ClassFileImporter;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

class ArquitecturaModularTest {

    @Test
    void controladoresNoDebenAccederARepositorios() {
        var clases = new ClassFileImporter().importPackages("com.foodlink.app");

        noClasses()
                .that().resideInAPackage("..controller..")
                .should().dependOnClassesThat().resideInAPackage("..repository..")
                .check(clases);
    }
}
