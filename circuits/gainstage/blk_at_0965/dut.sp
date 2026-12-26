* Adapted from Analog Circuits SKY130. analogtobi_0965, core. See docs/blocks.md.
.subckt blk_at_0965 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vout1 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n8 vb1 vss vss ${nmos} ${width}
${prefix}6 vout1 vin2 n8 vss ${nmos} ${width}
${prefix}7 n7 vin2 n8 vss ${nmos} ${width}
${prefix}8 n9 vin1 n8 vss ${nmos} ${width}
${prefix}9 vout2 vin1 n8 vss ${nmos} ${width}
C10 vout1 vss 1p
C11 vout1 vss 1p
C12 n7 vss 1p
C13 vout2 vss 1p
.ends blk_at_0965
