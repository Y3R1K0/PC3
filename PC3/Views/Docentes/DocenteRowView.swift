import SwiftUI

struct DocenteRowView: View {
    let docente: Docente

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(docente.nombreCompleto)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                if !docente.activo {
                    Text("Inactivo")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Text(docente.especialidad)
                .font(.subheadline)
                .foregroundStyle(.blue)

            Text(docente.correo)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
