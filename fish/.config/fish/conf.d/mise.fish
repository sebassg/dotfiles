# Activa mise (gestor de versiones de runtimes).
#
# Esto vivia en ~/.config/uwsm/env, que no se aplica nunca porque la sesion
# arranca por start-hyprland desde SDDM y no por uwsm. Resultado: mise estaba
# instalado pero no activo en ninguna shell. Su sitio natural es la config del
# shell, no la de la sesion grafica.
if status is-interactive
    and type -q mise
    mise activate fish | source
end
