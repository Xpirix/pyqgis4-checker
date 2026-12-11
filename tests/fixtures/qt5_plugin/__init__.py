from qgis.core import Qgis
from qgis.PyQt.QtCore import Qt

# PyQt6 scopes this enum, so the checker must find AlignmentFlag.
ALIGNMENT = Qt.AlignLeft

# Only visible when the QGIS bindings load: Qgis.MessageLevel.Info.
LEVEL = Qgis.Info
