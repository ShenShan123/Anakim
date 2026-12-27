* Analog Circuits SKY130, analogtobi_1169. See docs/source-audit.md.
.subckt port_at_1169 vb2 vb3 vb4 vcont1 vdd vout1 vout2 vss
${prefix}1 n10 n11 vss n21 ${nmos} ${width}
${prefix}2 n16 n15 vss n23 ${nmos} ${width}
${prefix}3 n20 n24 vss n26 ${nmos} ${width}
${prefix}4 n12 n14 vss n22 ${nmos} ${width}
${prefix}5 n16 n10 vss n27 ${nmos} ${width}
${prefix}6 n19 n28 n17 n8 ${nmos} ${width}
${prefix}7 n10 n16 vss n25 ${nmos} ${width}
L8 n24 wireL8 1u
RL8 wireL8 n16 1
L9 n9 wireL9 1u
RL9 wireL9 n20 1
L10 n9 wireL10 1u
RL10 wireL10 n12 1
L11 n14 wireL11 1u
RL11 wireL11 n10 1
L12 n9 wireL12 1u
RL12 wireL12 n24 1
L13 n9 wireL13 1u
RL13 wireL13 n14 1
C14 n16 n11 1p
C15 n10 n15 1p
C16 vdd vss 1p
C17 vdd n9 1p
C18 n18 n24 1p
C19 n9 vss 1p
C20 vout2 n20 1p
C21 n9 vss 1p
C22 vout1 n12 1p
C23 n18 n14 1p
C24 n9 vss 1p
C25 n19 n24 1p
C26 n19 n24 1p
C27 n17 n14 1p
C28 n17 n14 1p
R29 n13 vb4 10k
R30 n15 n13 10k
R31 n11 n13 10k
R32 n21 vss 10k
R33 n23 vss 10k
R34 n18 vb2 10k
R35 n26 vss 10k
R36 n22 vss 10k
R37 n27 vss 10k
R38 n25 vss 10k
R39 n19 vss 10k
R40 n17 vss 10k
R41 n28 vcont1 10k
R42 vss n8 10k
${prefix}43 n9 vb3 vdd vdd ${pmos} ${mir}
.ends port_at_1169
