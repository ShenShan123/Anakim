* Adapted from Analog Circuits SKY130. analogtobi_1072, core. See docs/blocks.md.
.subckt blk_at_1072 vdd vin1 vin2 vout1 vout2 vout3 vss
${prefix}1 n8 n8 vout3 vdd ${pmos} ${mir}
${prefix}2 n9 n8 vin1 vdd ${pmos} ${mir}
${prefix}3 n9 n8 vin1 vdd ${pmos} ${mir}
${prefix}4 vout2 vout1 vout3 vdd ${pmos} ${mir}
${prefix}5 vout1 n7 vout3 vdd ${pmos} ${mir}
${prefix}6 vout1 n7 vout3 vdd ${pmos} ${mir}
${prefix}7 n7 n7 vin1 vdd ${pmos} ${mir}
${prefix}8 n8 n8 vin2 vss ${nmos} ${width}
${prefix}9 n9 n8 vss vss ${nmos} ${width}
${prefix}10 vout2 vout1 vss vss ${nmos} ${width}
${prefix}11 vout1 n7 vin2 vss ${nmos} ${width}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
C13 vout1 n8 1p
C14 n8 vout1 1p
C15 n9 n7 1p
C16 n7 n9 1p
.ends blk_at_1072
