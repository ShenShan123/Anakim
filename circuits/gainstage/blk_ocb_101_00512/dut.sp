* Adapted from Analog Circuits SKY130. ocb_sky130_101_00512, core. See docs/blocks.md.
.subckt blk_ocb_101_00512 vdd vin1 vout1 vss
C1 vin1 vout1 1p
R2 vin1 n5 10k
C3 n5 n4 1p
${prefix}4 n6 vin1 n7 vss ${nmos} ${width}
${prefix}5 n6 n10 vdd vdd ${pmos} ${mir}
G6 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n10 n10 vdd vdd ${pmos} ${mir}
G8 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n6 n4 n8 vss ${nmos} ${width}
${prefix}10 n6 n11 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
G13 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 vout1 n6 n9 vss ${nmos} ${width}
${prefix}15 vout1 n12 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
.ends blk_ocb_101_00512
