* Adapted from Analog Circuits SKY130. analogtobi_1894, core. See docs/blocks.md.
.subckt blk_at_1894 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n8 vss ${nmos} ${width}
${prefix}3 n8 n6 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n6 vss vss ${nmos} ${width}
${prefix}7 n6 n7 vdd vdd ${pmos} ${mir}
R8 vdd n9 10k
R9 n7 vss 10k
${prefix}10 n7 n7 n9 vdd ${pmos} ${mir}
.ends blk_at_1894
