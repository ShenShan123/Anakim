* Adapted from Analog Circuits SKY130. analogtobi_0928, core. See docs/blocks.md.
.subckt blk_at_0928 vb1 vb2 vb3 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb2 n11 vdd ${pmos} ${mir}
${prefix}2 vout1 vb2 n12 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 n10 vcm1 vss vss ${nmos} ${width}
${prefix}6 n13 vin2 n10 vss ${nmos} ${width}
${prefix}7 n14 vin1 n10 vss ${nmos} ${width}
${prefix}8 vout2 vb3 n13 vss ${nmos} ${width}
${prefix}9 vout1 vb3 n14 vss ${nmos} ${width}
.ends blk_at_0928
