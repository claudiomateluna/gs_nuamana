// @vitest-environment node
import { describe, it, expect } from 'vitest'
import type { Perfil, Unidad, PerfilUnidad } from '@/types'

const mockUnidades: Unidad[] = [
  { id: 1, nombre: 'Manada', rama: 'Lobatos' },
  { id: 2, nombre: 'Bandada', rama: 'Golondrinas' },
  { id: 3, nombre: 'Tropa', rama: 'Scouts' },
  { id: 4, nombre: 'Compañía', rama: 'Guías' },
  { id: 5, nombre: 'Avanzada', rama: 'Pioneros' },
  { id: 6, nombre: 'Clan', rama: 'Caminantes' },
]

/**
 * Función que replica la lógica de consolidación de unidades permitidas
 * según el perfil del usuario (idéntica a la implementada en DashboardContext).
 */
function calcularUnidadesAsignadas(perfil: Perfil | null, todasLasUnidades: Unidad[]): Unidad[] {
  if (!perfil) return []

  // Admin (rol_id === 1): acceso a todas las unidades
  if (perfil.rol_id === 1) {
    return todasLasUnidades
  }

  // Dirigente (2) y Guiadora (3): Multi-unidad permitida
  if (perfil.rol_id === 2 || perfil.rol_id === 3) {
    const idsAsignados = new Set<number>()
    if (perfil.unidad_id) idsAsignados.add(perfil.unidad_id)
    perfil.perfiles_unidades?.forEach(pu => idsAsignados.add(pu.unidad_id))
    return todasLasUnidades.filter(u => idsAsignados.has(u.id))
  }

  // NNJ (roles 9..15) y Apoderados (rol 8): Estrictamente unidad única
  if (perfil.unidad_id) {
    return todasLasUnidades.filter(u => u.id === perfil.unidad_id)
  }

  return []
}

describe('Asignación Multi-Unidad para Dirigentes y Guiadoras', () => {
  it('Dirigente (rol_id: 2) con múltiples unidades asignadas recibe la lista consolidada', () => {
    const dirigente: Perfil = {
      id: 'd0000000-0000-0000-0000-000000000001',
      nombres: 'Pedro',
      apellidos: 'Dirigente',
      rut: '12.345.678-9',
      rol_id: 2,
      unidad_id: 1, // Unidad principal: Manada
      perfiles_unidades: [
        { perfil_id: 'd0000000-0000-0000-0000-000000000001', unidad_id: 1, es_principal: true },
        { perfil_id: 'd0000000-0000-0000-0000-000000000001', unidad_id: 3, es_principal: false }, // Adicional: Tropa
      ]
    }

    const asignadas = calcularUnidadesAsignadas(dirigente, mockUnidades)
    expect(asignadas.length).toBe(2)
    expect(asignadas.map(u => u.nombre)).toEqual(['Manada', 'Tropa'])
  })

  it('Guiadora (rol_id: 3) con múltiples unidades asignadas recibe la lista consolidada', () => {
    const guiadora: Perfil = {
      id: 'g0000000-0000-0000-0000-000000000001',
      nombres: 'Camila',
      apellidos: 'Guiadora',
      rut: '14.222.333-4',
      rol_id: 3,
      unidad_id: 2, // Bandada
      perfiles_unidades: [
        { perfil_id: 'g0000000-0000-0000-0000-000000000001', unidad_id: 2, es_principal: true },
        { perfil_id: 'g0000000-0000-0000-0000-000000000001', unidad_id: 4, es_principal: false }, // Compañía
        { perfil_id: 'g0000000-0000-0000-0000-000000000001', unidad_id: 5, es_principal: false }, // Avanzada
      ]
    }

    const asignadas = calcularUnidadesAsignadas(guiadora, mockUnidades)
    expect(asignadas.length).toBe(3)
    expect(asignadas.map(u => u.nombre)).toEqual(['Bandada', 'Compañía', 'Avanzada'])
  })

  it('NNJ (rol_id: 9..15) se mantiene estrictamente en una única unidad aunque existieran filas espurias', () => {
    const nnj: Perfil = {
      id: 'n0000000-0000-0000-0000-000000000001',
      nombres: 'Martín',
      apellidos: 'Lobato',
      rut: '23.456.789-0',
      rol_id: 9, // Lobato
      unidad_id: 1, // Manada
      perfiles_unidades: [
        { perfil_id: 'n0000000-0000-0000-0000-000000000001', unidad_id: 1, es_principal: true },
        { perfil_id: 'n0000000-0000-0000-0000-000000000001', unidad_id: 2, es_principal: false }, // Espurio
      ]
    }

    const asignadas = calcularUnidadesAsignadas(nnj, mockUnidades)
    expect(asignadas.length).toBe(1)
    expect(asignadas[0].nombre).toBe('Manada')
  })

  it('Apoderado (rol_id: 8) no accede a multi-unidad', () => {
    const apoderado: Perfil = {
      id: 'a0000000-0000-0000-0000-000000000001',
      nombres: 'María',
      apellidos: 'Apoderada',
      rut: '10.111.222-3',
      rol_id: 8,
      unidad_id: 1,
    }

    const asignadas = calcularUnidadesAsignadas(apoderado, mockUnidades)
    expect(asignadas.length).toBe(1)
    expect(asignadas[0].nombre).toBe('Manada')
  })

  it('Admin (rol_id: 1) accede a todas las unidades del grupo', () => {
    const admin: Perfil = {
      id: 'ad000000-0000-0000-0000-000000000001',
      nombres: 'Super',
      apellidos: 'Admin',
      rut: '1.222.333-4',
      rol_id: 1,
      unidad_id: null,
    }

    const asignadas = calcularUnidadesAsignadas(admin, mockUnidades)
    expect(asignadas.length).toBe(6)
  })
})
