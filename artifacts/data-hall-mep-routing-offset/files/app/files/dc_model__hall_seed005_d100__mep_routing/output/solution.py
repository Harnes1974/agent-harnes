import sys
import numpy as np
import ifcopenshell
import ifcopenshell.api

def solve():
    out_path = sys.argv[1] if len(sys.argv) > 1 else "output/model.ifc"
    model = ifcopenshell.file(schema="IFC4")
    project = ifcopenshell.api.run("root.create_entity", model, ifc_class="IfcProject", name="Data Hall Project")
    ifcopenshell.api.run("unit.assign_unit", model)
    site = ifcopenshell.api.run("root.create_entity", model, ifc_class="IfcSite", name="Site")
    building = ifcopenshell.api.run("root.create_entity", model, ifc_class="IfcBuilding", name="Building")
    ifcopenshell.api.run("spatial.assign_container", model, products=[building], relating_structure=site)
    storey = ifcopenshell.api.run("root.create_entity", model, ifc_class="IfcBuildingStorey", name="Storey")
    ifcopenshell.api.run("spatial.assign_container", model, products=[storey], relating_structure=building)

    def set_pos(product, x, y, z):
        matrix = np.eye(4)
        matrix[0, 3] = x
        matrix[1, 3] = y
        matrix[2, 3] = z
        ifcopenshell.api.run("geometry.edit_object_placement", model, product=product, matrix=matrix)

    def add_property(product, pset_name, prop_name, value):
        pset = ifcopenshell.api.run("pset.add_pset", model, product=product, name=pset_name)
        ifcopenshell.api.run("pset.add_property", model, product=product, pset=pset, name=prop_name, value=value)

    col_x = [150, 7350, 14550,
