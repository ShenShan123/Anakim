* PMOS error pair, NMOS mirror and PMOS pass element.
.subckt pmos_input vref out bias vdd vss
Ebp bp vss vol='v(vdd)-v(bias)'
${prefix}1 ref fb src vdd ${pmos} ${inp}
${prefix}2 gate vref src vdd ${pmos} ${inp}
${prefix}3 ref ref vss vss ${nmos} ${mir}
${prefix}4 gate ref vss vss ${nmos} ${mir}
${prefix}5 src bp vdd vdd ${pmos} ${tail}
${prefix}6 out gate vdd vdd ${pmos} ${drive} M=8
Rtop out fb 100k
Rbot fb vss 400k
Cgate gate vss 'ccpf*1p'
.ends pmos_input
