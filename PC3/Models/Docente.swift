import Foundation
import SwiftData

@Model
final class Docente {
    var nombre: String
    var apellido: String
    var correo: String
    var especialidad: String

    var telefono: String = ""
    var fechaNacimiento: Date = Date()
    var fechaContratacion: Date = Date()
    var activo: Bool = true

    var nombreCompleto: String {
        "\(nombre) \(apellido)"
    }

    init(
        nombre: String,
        apellido: String,
        correo: String,
        especialidad: String,
        telefono: String = "",
        fechaNacimiento: Date = Date(),
        fechaContratacion: Date = Date(),
        activo: Bool = true
    ) {
        self.nombre = nombre
        self.apellido = apellido
        self.correo = correo
        self.especialidad = especialidad
        self.telefono = telefono
        self.fechaNacimiento = fechaNacimiento
        self.fechaContratacion = fechaContratacion
        self.activo = activo
    }
}
