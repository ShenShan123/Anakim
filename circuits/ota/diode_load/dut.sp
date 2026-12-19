* Single-ended transconductor with two independent diode loads.
.subckt diode_load ip im out bias vdd vss
${prefix}1 ref ip src vss ${nmos} ${inp}
${prefix}2 out im src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 out out vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
.ends diode_load
