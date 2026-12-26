* Adapted from Analog Circuits SKY130. analogtobi_0926, core. See docs/blocks.md.
.subckt blk_at_0926 vb1 vb2 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vin2 n10 vdd ${pmos} ${mir}
${prefix}2 n9 vin1 n10 vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n10 vcm1 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n11 vss vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n9 vb2 vss vss ${nmos} ${width}
${prefix}9 vout2 n9 vss vss ${nmos} ${width}
C10 n11 vout1 1p
C11 n9 vout2 1p
.ends blk_at_0926
