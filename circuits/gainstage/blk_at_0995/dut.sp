* Adapted from Analog Circuits SKY130. analogtobi_0995, core. See docs/blocks.md.
.subckt blk_at_0995 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n9 vss n8 vdd ${pmos} ${mir}
${prefix}2 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 vss vss ${nmos} ${width}
${prefix}6 n6 vb1 vss vss ${nmos} ${width}
${prefix}7 n7 vout1 n6 vss ${nmos} ${width}
${prefix}8 n8 vin1 n6 vss ${nmos} ${width}
C9 vout1 n9 1p
.ends blk_at_0995
