* Adapted from Analog Circuits SKY130. analogtobi_2142, core. See docs/blocks.md.
.subckt blk_at_2142 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n9 n9 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n6 n10 ${pmos} ${mir}
${prefix}4 n9 vin1 n6 n10 ${pmos} ${mir}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n7 n7 vdd vdd ${pmos} ${mir}
R8 n8 vss 10k
${prefix}9 vb1 n9 n8 vss ${nmos} ${width}
${prefix}10 n9 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2142
