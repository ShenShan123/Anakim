* Adapted from Analog Circuits SKY130. ocb_sky130_101_09964, core. See docs/blocks.md.
.subckt blk_ocb_101_09964 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n5 vss ${nmos} ${width}
${prefix}2 n4 n8 vdd vdd ${pmos} ${mir}
G3 n5 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 vout1 10k
C7 vin1 vout1 1p
${prefix}8 vout1 n4 n6 vss ${nmos} ${width}
${prefix}9 vout1 n9 vdd vdd ${pmos} ${mir}
G10 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 vout1 1p
${prefix}14 vout1 n4 n7 vss ${nmos} ${width}
${prefix}15 vout1 n10 vdd vdd ${pmos} ${mir}
G16 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 vout1 1p
C20 n4 vout1 1p
.ends blk_ocb_101_09964
