import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class DocenteViewModel {
    private(set) var docentes: [Docente] = []
    private(set) var docenteEnEdicion: Docente?

    var busqueda = ""
    var mostrarFormulario = false
    var mensajeError: String?

    // Datos temporales del formulario.
    var nombre = ""
    var apellido = ""
    var correo = ""
    var especialidad = ""
    var telefono = ""
    var fechaNacimiento = Date()
    var fechaContratacion = Date()
    var activo = true

    var estaEditando: Bool {
        docenteEnEdicion != nil
    }

    var docentesFiltrados: [Docente] {
        let texto = limpiar(busqueda)

        guard !texto.isEmpty else {
            return docentes
        }

        return docentes.filter { docente in
            [
                docente.nombreCompleto,
                docente.correo,
                docente.especialidad,
                docente.telefono
            ].contains { campo in
                campo.localizedStandardContains(texto)
            }
        }
    }

    var formularioValido: Bool {
        let camposCompletos = [
            nombre,
            apellido,
            correo,
            especialidad,
            telefono
        ].allSatisfy { !limpiar($0).isEmpty }

        let correoValido = limpiar(correo).range(
            of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#,
            options: .regularExpression
        ) != nil

        let cantidadDigitos = telefono.filter(\.isNumber).count
        let telefonoValido = (7...15).contains(cantidadDigitos)

        let calendario = Calendar.current
        let nacimiento = calendario.startOfDay(for: fechaNacimiento)
        let contratacion = calendario.startOfDay(for: fechaContratacion)
        let hoy = calendario.startOfDay(for: Date())

        let fechasValidas = nacimiento <= contratacion &&
            contratacion <= hoy

        return camposCompletos &&
            correoValido &&
            telefonoValido &&
            fechasValidas
    }

    func cargar(context: ModelContext) {
        do {
            let descriptor = FetchDescriptor<Docente>(
                sortBy: [
                    SortDescriptor(\Docente.apellido),
                    SortDescriptor(\Docente.nombre)
                ]
            )

            docentes = try context.fetch(descriptor)
            mensajeError = nil
        } catch {
            mensajeError = "No se pudieron cargar los docentes."
        }
    }

    func prepararCreacion() {
        docenteEnEdicion = nil

        nombre = ""
        apellido = ""
        correo = ""
        especialidad = ""
        telefono = ""

        let hoy = Date()
        fechaNacimiento = hoy
        fechaContratacion = hoy
        activo = true

        mensajeError = nil
        mostrarFormulario = true
    }

    func prepararEdicion(_ docente: Docente) {
        docenteEnEdicion = docente

        nombre = docente.nombre
        apellido = docente.apellido
        correo = docente.correo
        especialidad = docente.especialidad
        telefono = docente.telefono
        fechaNacimiento = docente.fechaNacimiento
        fechaContratacion = docente.fechaContratacion
        activo = docente.activo

        mensajeError = nil
        mostrarFormulario = true
    }

    func guardar(context: ModelContext) -> Bool {
        guard formularioValido else {
            mensajeError = "Revisa los campos antes de guardar."
            return false
        }

        let docente: Docente

        if let existente = docenteEnEdicion {
            docente = existente
        } else {
            docente = Docente(
                nombre: "",
                apellido: "",
                correo: "",
                especialidad: ""
            )

            context.insert(docente)
        }

        docente.nombre = limpiar(nombre)
        docente.apellido = limpiar(apellido)
        docente.correo = limpiar(correo).lowercased()
        docente.especialidad = limpiar(especialidad)
        docente.telefono = limpiar(telefono)
        docente.fechaNacimiento = fechaNacimiento
        docente.fechaContratacion = fechaContratacion
        docente.activo = activo

        do {
            try context.save()
        } catch {
            context.rollback()
            mensajeError = "No se pudo guardar el docente. Inténtalo nuevamente."
            return false
        }

        cargar(context: context)
        return true
    }

    func eliminar(context: ModelContext) -> Bool {
        guard let docente = docenteEnEdicion else {
            return false
        }

        context.delete(docente)

        do {
            try context.save()
        } catch {
            context.rollback()
            mensajeError = "No se pudo eliminar el docente. Inténtalo nuevamente."
            return false
        }

        docenteEnEdicion = nil
        cargar(context: context)
        return true
    }

    private func limpiar(_ texto: String) -> String {
        texto.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
