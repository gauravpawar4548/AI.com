def hanoi(n, source, target, auxiliary, moves=[]):
    if n == 0:
        return
    # Move n-1 disks from source to auxiliary
    hanoi(n-1, source, target, auxiliary, moves)
    # Move nth disk from source to target
    moves.append(f"Move disk {n} from {source} to {target}")
    # Move n-1 disks from auxiliary to target
    hanoi(n-1, auxiliary, target, source, moves)
    return moves

# Example: 3 disks
N = 3
moves = hanoi(N, 'A', 'C', 'B')
print("Sequence of moves:")
for m in moves:
    print(m)
print("Total moves:", len(moves))


write implement BFS
  from collections import deque

def bfs(graph, start, goal):
    visited = set()
    queue = deque([(start, [start])])  # store node and path

    traversal_order = []

    while queue:
        node, path = queue.popleft()
        if node not in visited:
            visited.add(node)
            traversal_order.append(node)
            if node == goal:
                return traversal_order, path  # return traversal and shortest path
            for neighbor in graph.get(node, []):
                if neighbor not in visited:
                    queue.append((neighbor, path + [neighbor]))
    return traversal_order, None

# Example graph (adjacency list)
graph = {
    'A': ['B', 'C'],
    'B': ['D', 'E'],
    'C': ['F'],
    'D': [],
    'E': ['F'],
    'F': []
}

start_node = 'A'
goal_node = 'F'

traversal, shortest_path = bfs(graph, start_node, goal_node)

print("BFS Traversal Order:", traversal)
print("Shortest path from", start_node, "to", goal_node, ":", shortest_path)



   //implements a serch algorithm  shortest path from starting city to goal city

  from heapq import heappush, heappop

# Graph: adjacency list with edge costs
graph = {
    'Arad': [('Zerind', 75), ('Sibiu', 140), ('Timisoara', 118)],
    'Zerind': [('Oradea', 71), ('Arad', 75)],
    'Oradea': [('Zerind', 71), ('Sibiu', 151)],
    'Sibiu': [('Arad', 140), ('Oradea', 151), ('Fagaras', 99), ('RimnicuVilcea', 80)],
    'Fagaras': [('Sibiu', 99), ('Bucharest', 211)],
    'RimnicuVilcea': [('Sibiu', 80), ('Pitesti', 97), ('Craiova', 146)],
    'Pitesti': [('RimnicuVilcea', 97), ('Craiova', 138), ('Bucharest', 101)],
    'Craiova': [('RimnicuVilcea', 146), ('Pitesti', 138)],
    'Bucharest': [('Fagaras', 211), ('Pitesti', 101), ('Giurgiu', 90)],
    'Timisoara': [('Arad', 118), ('Lugoj', 111)],
    'Lugoj': [('Timisoara', 111), ('Mehadia', 70)],
    'Mehadia': [('Lugoj', 70), ('Drobeta', 75)],
    'Drobeta': [('Mehadia', 75), ('Craiova', 120)],
    'Giurgiu': [('Bucharest', 90)]
}

# Heuristic: straight-line distance to Bucharest
h = {
    'Arad': 366, 'Bucharest': 0, 'Craiova': 160, 'Drobeta': 242, 'Fagaras': 176,
    'Giurgiu': 77, 'Lugoj': 244, 'Mehadia': 241, 'Oradea': 380, 'Pitesti': 100,
    'RimnicuVilcea': 193, 'Sibiu': 253, 'Timisoara': 329, 'Zerind': 374
}

def a_star(start, goal):
    open_list = []
    heappush(open_list, (h[start], 0, start, [start]))  # (f = g+h, g, node, path)
    visited = set()
    
    while open_list:
        f, g, node, path = heappop(open_list)
        if node == goal:
            return path, g
        if node in visited:
            continue
        visited.add(node)
        for neighbor, cost in graph.get(node, []):
            if neighbor not in visited:
                heappush(open_list, (g + cost + h[neighbor], g + cost, neighbor, path + [neighbor]))
    return None, float('inf')

# Example: start from Arad to Bucharest
path, total_cost = a_star('Arad', 'Bucharest')
print("A* Search Path:", path)
print("Total Path Cost:", total_cost)


  // greedy BFs result
  from heapq import heappush, heappop

# Same graph and heuristic as before
graph = {
    'Arad': [('Zerind', 75), ('Sibiu', 140), ('Timisoara', 118)],
    'Zerind': [('Oradea', 71), ('Arad', 75)],
    'Oradea': [('Zerind', 71), ('Sibiu', 151)],
    'Sibiu': [('Arad', 140), ('Oradea', 151), ('Fagaras', 99), ('RimnicuVilcea', 80)],
    'Fagaras': [('Sibiu', 99), ('Bucharest', 211)],
    'RimnicuVilcea': [('Sibiu', 80), ('Pitesti', 97), ('Craiova', 146)],
    'Pitesti': [('RimnicuVilcea', 97), ('Craiova', 138), ('Bucharest', 101)],
    'Craiova': [('RimnicuVilcea', 146), ('Pitesti', 138)],
    'Bucharest': [('Fagaras', 211), ('Pitesti', 101), ('Giurgiu', 90)],
    'Timisoara': [('Arad', 118), ('Lugoj', 111)],
    'Lugoj': [('Timisoara', 111), ('Mehadia', 70)],
    'Mehadia': [('Lugoj', 70), ('Drobeta', 75)],
    'Drobeta': [('Mehadia', 75), ('Craiova', 120)],
    'Giurgiu': [('Bucharest', 90)]
}

h = {
    'Arad': 366, 'Bucharest': 0, 'Craiova': 160, 'Drobeta': 242, 'Fagaras': 176,
    'Giurgiu': 77, 'Lugoj': 244, 'Mehadia': 241, 'Oradea': 380, 'Pitesti': 100,
    'RimnicuVilcea': 193, 'Sibiu': 253, 'Timisoara': 329, 'Zerind': 374
}

def greedy_best_first(start, goal):
    open_list = []
    heappush(open_list, (h[start], start, [start]))  # (priority = h(n), node, path)
    visited = set()
    nodes_expanded = 0
    
    while open_list:
        _, node, path = heappop(open_list)
        if node == goal:
            return path, nodes_expanded
        if node in visited:
            continue
        visited.add(node)
        nodes_expanded += 1
        for neighbor, _ in graph.get(node, []):
            if neighbor not in visited:
                heappush(open_list, (h[neighbor], neighbor, path + [neighbor]))
    return None, nodes_expanded

# Example: start from Arad to Bucharest
gbfs_path, gbfs_expanded = greedy_best_first('Arad', 'Bucharest')
print("Greedy Best-First Search Path:", gbfs_path)
print("Number of nodes expanded:", gbfs_expanded)


  // gallon jugs 

  from collections import deque

def water_jug_bfs():
    start = (0, 0)  # (4-gal, 3-gal)
    goal = (2, _)   # 2 gallons in 4-gallon jug, _ = any
    visited = set()
    queue = deque([(start, [start])])

    while queue:
        (x, y), path = queue.popleft()
        if x == 2:
            return path
        if (x, y) in visited:
            continue
        visited.add((x, y))
        # All possible moves
        moves = [
            (4, y), (0, y),       # fill/empty 4-gal
            (x, 3), (x, 0),       # fill/empty 3-gal
            (min(x + y, 4), max(0, x + y - 4)),  # pour 3->4
            (max(0, x + y - 3), min(x + y, 3))   # pour 4->3
        ]
        for m in moves:
            if m not in visited:
                queue.append((m, path + [m]))

# Run and print solution
solution = water_jug_bfs()
print("Sequence of states to goal:")
for state in solution:
    print(state)


      ///


      ///  logic Prolog 

      from pyswip import Prolog

# Create Prolog instance
prolog = Prolog()

# Define Prolog knowledge base (same as above)
prolog.assertz("male(john)")
prolog.assertz("male(peter)")
prolog.assertz("male(mike)")
prolog.assertz("male(tom)")

prolog.assertz("female(linda)")
prolog.assertz("female(susan)")
prolog.assertz("female(anna)")

prolog.assertz("parent(john, peter)")
prolog.assertz("parent(john, susan)")
prolog.assertz("parent(linda, peter)")
prolog.assertz("parent(linda, susan)")
prolog.assertz("parent(peter, mike)")
prolog.assertz("parent(anna, mike)")
prolog.assertz("parent(susan, tom)")

# Define rules
prolog.assertz("father(X, Y) :- parent(X, Y), male(X)")
prolog.assertz("mother(X, Y) :- parent(X, Y), female(X)")
prolog.assertz("sibling(X, Y) :- parent(Z, X), parent(Z, Y), X \\= Y")
prolog.assertz("grandparent(X, Y) :- parent(X, Z), parent(Z, Y)")
prolog.assertz("grandfather(X, Y) :- grandparent(X, Y), male(X)")
prolog.assertz("grandmother(X, Y) :- grandparent(X, Y), female(X)")

# ---------- Test Queries ----------
print("Fathers:")
for result in prolog.query("father(X, Y)"):
    print(result)

print("\nSiblings:")
for result in prolog.query("sibling(X, Y)"):
    print(result)

print("\nGrandparents:")
for result in prolog.query("grandparent(X, Y)"):
    print(result)



///implements Naive Bayes

import pandas as pd
from sklearn.preprocessing import LabelEncoder
from sklearn.naive_bayes import CategoricalNB
import numpy as np

# Step 1: Dataset
data = {
    'Outlook': ['Sunny','Sunny','Overcast','Rain','Rain','Rain','Overcast',
                'Sunny','Sunny','Rain','Sunny','Overcast','Overcast','Rain'],
    'Temperature': ['Hot','Hot','Hot','Mild','Cool','Cool','Cool',
                    'Mild','Cool','Mild','Mild','Mild','Hot','Mild'],
    'Humidity': ['High','High','High','High','Normal','Normal','High',
                 'High','Normal','Normal','Normal','High','Normal','High'],
    'Wind': ['Weak','Strong','Weak','Weak','Weak','Strong','Strong',
             'Weak','Weak','Weak','Strong','Strong','Weak','Strong'],
    'PlayTennis': ['No','No','Yes','Yes','Yes','No','Yes',
                   'No','Yes','Yes','Yes','Yes','Yes','No']
}

df = pd.DataFrame(data)
print("=== Dataset ===")
print(df)

# Step 2: Encode each column separately
encoders = {}
for col in df.columns:
    le = LabelEncoder()
    df[col] = le.fit_transform(df[col])
    encoders[col] = le

X = df[['Outlook', 'Temperature', 'Humidity', 'Wind']]
y = df['PlayTennis']

# Step 3: Train Naive Bayes model
model = CategoricalNB()
model.fit(X, y)

# Step 4: Prior Probabilities
classes = model.classes_
priors = model.class_count_ / np.sum(model.class_count_)

print("\n=== Prior Probabilities ===")
for c, p in zip(classes, priors):
    print(f"P(Class={c}) = {p:.3f}")

# Step 5: Likelihood
print("\n=== Likelihood (Conditional Probabilities) ===")
for i, feature in enumerate(X.columns):
    print(f"\nFeature: {feature}")
    for c_index, c in enumerate(classes):
        probs = np.exp(model.feature_log_prob_[i][c_index])
        print(f"  Class {c}: {probs}")

# Step 6: Prediction
sample = pd.DataFrame([['Sunny','Cool','Normal','Weak']],
                      columns=['Outlook','Temperature','Humidity','Wind'])

# Encode each column with its respective encoder
for col in sample.columns:
    sample[col] = encoders[col].transform(sample[col])

pred = model.predict(sample)
result = "Play Tennis = Yes" if pred[0] == 1 else "Play Tennis = No"

print("\nPrediction for (Sunny, Cool, Normal, Weak):", result)


  ///first order logic CNF

  # Resolution Refutation Principle in First-Order Logic
# Example: Prove whether "Q" can be inferred from given knowledge base

# Step 1: Represent Knowledge Base in CNF
# (P ∨ Q), (¬Q ∨ R), (¬R)

def resolve(ci, cj):
    """Resolve two clauses if possible"""
    for di in ci:
        for dj in cj:
            if di == ("~" + dj) or ("~" + di) == dj:
                new_clause = list(set(ci + cj))
                new_clause.remove(di)
                new_clause.remove(dj)
                return new_clause
    return None


def resolution(kb, query):
    """Apply resolution refutation to check entailment"""
    # Negate the query and add to knowledge base
    negated_query = ["~" + query]
    clauses = kb + [negated_query]
    print("\nInitial Clauses (CNF):", clauses)

    new = []
    while True:
        n = len(clauses)
        pairs = [(clauses[i], clauses[j]) for i in range(n) for j in range(i + 1, n)]

        for (ci, cj) in pairs:
            resolvent = resolve(ci, cj)
            if resolvent is not None:
                if resolvent == []:
                    print("\n Empty clause derived — Query is proved TRUE.")
                    return True
                if resolvent not in new and resolvent not in clauses:
                    new.append(resolvent)

        if set(map(tuple, new)).issubset(set(map(tuple, clauses))):
            print("\n No new clauses can be added — Query cannot be proved.")
            return False

        clauses += new


# Step 2: Define Knowledge Base (KB) in CNF form
# Example KB:
# 1. P ∨ Q
# 2. ¬Q ∨ R
# 3. ¬R
kb = [
    ["P", "Q"],
    ["~Q", "R"],
    ["~R"]
]

# Step 3: Define query
query = "P"

# Step 4: Run resolution
print("Resolution Refutation Principle in FOL")
print("----------------------------------------")
result = resolution(kb, query)

if result:
    print(f"\nConclusion: '{query}' is proved TRUE using resolution.")
else:
    print(f"\nConclusion: '{query}' cannot be proved from given knowledge base.")


  ///Semantic network and inheritance query


  # Simple Semantic Network Program

network = {
    "Dog": {"is-a": "Mammal", "has": "tail", "can": "bark"},
    "Mammal": {"has": "four legs"}
}

def query(obj, relation, value):
    if relation in network.get(obj, {}) and network[obj][relation] == value:
        return True
    if "is-a" in network.get(obj, {}):
        parent = network[obj]["is-a"]
        return query(parent, relation, value)
    return False

# Show Network
print("Semantic Network:")
for obj, rels in network.items():
    for r, v in rels.items():
        print(f"{obj} --{r}--> {v}")

# Queries
print("\nQuery Results:")
print("Does a Dog have four legs?", "Yes" if query("Dog", "has", "four legs") else "No")
print("Can a Dog bark?", "Yes" if query("Dog", "can", "bark") else "No")
print("Does a Dog have feathers?", "Yes" if query("Dog", "has", "feathers") else "No")



  ////


  /// Nim game 

  # Nim Game: piles of stones
def minimax(piles, depth, maximizing):
    if depth == 0 or sum(piles) == 0:  # terminal node
        return sum(piles) if maximizing else -sum(piles), None

    if maximizing:
        max_val, best_move = float('-inf'), None
        for i, pile in enumerate(piles):
            for take in range(1, pile+1):
                new_piles = piles.copy()
                new_piles[i] -= take
                val, _ = minimax(new_piles, depth-1, False)
                if val > max_val:
                    max_val, best_move = val, (i, take)
        return max_val, best_move
    else:
        min_val, best_move = float('inf'), None
        for i, pile in enumerate(piles):
            for take in range(1, pile+1):
                new_piles = piles.copy()
                new_piles[i] -= take
                val, _ = minimax(new_piles, depth-1, True)
                if val < min_val:
                    min_val, best_move = val, (i, take)
        return min_val, best_move

# Example usage
piles = [3, 4, 5]   # initial piles
depth_limit = 4
utility, move = minimax(piles, depth_limit, True)
print("Optimal move:", move, "Utility:", utility)


  ///Alpha Beta Purning


  nodes_visited = 0
pruned_nodes = []

- nodes_visited
    nodes_visited += 1
    if depth == 0 or sum(piles) == 0:
        return sum(piles) if maximizing else -sum(piles), None

    if maximizing:
        max_val, best_move = float('-inf'), None
        for i, pile in enumerate(piles):
            for take in range(1, pile+1):
                new_piles = piles.copy()
                new_piles[i] -= take
                val, _ = alphabeta(new_piles, depth-1, alpha, beta, False)
                if val > max_val:
                    max_val, best_move = val, (i, take)
                alpha = max(alpha, val)
                if beta <= alpha:
                    pruned_nodes.append((i, take))
                    break
        return max_val, best_move
    else:
        min_val, best_move = float('inf'), None
        for i, pile in enumerate(piles):
            for take in range(1, pile+1):
                new_piles = piles.copy()
                new_piles[i] -= take
                val, _ = alphabeta(new_piles, depth-1, alpha, beta, True)
                if val < min_val:
                    min_val, best_move = val, (i, take)
                beta = min(beta, val)
                if beta <= alpha:
                    pruned_nodes.append((i, take))
                    break
        return min_val, best_move

# Example usage
piles = [3, 4, 5]
depth_limit = 4
nodes_visited = 0
pruned_nodes = []
utility, move = alphabeta(piles, depth_limit, float('-inf'), float('inf'), True)
print("Optimal move:", move, "Utility:", utility)
print("Nodes visited:", nodes_visited)
print("Pruned nodes:", pruned_nodes)



  ///Tie Tac the game implementation


  # Tic-Tac-Toe with Minimax
def print_board(board):
    for i in range(3):
        print(board[i*3:(i+1)*3])
    print()

def check_winner(board):
    wins = [(0,1,2),(3,4,5),(6,7,8),(0,3,6),(1,4,7),(2,5,8),(0,4,8),(2,4,6)]
    for a,b,c in wins:
        if board[a]==board[b]==board[c] and board[a] != ' ':
            return board[a]
    if ' ' not in board:
        return 'Tie'
    return None

def minimax(board, maximizing):
    winner = check_winner(board)
    if winner == 'O': return 1, None
    if winner == 'X': return -1, None
    if winner == 'Tie': return 0, None

    if maximizing:
        max_val, best_move = -float('inf'), None
        for i in range(9):
            if board[i]==' ':
                board[i]='O'
                val,_ = minimax(board, False)
                board[i]=' '
                if val>max_val: max_val,best_move = val,i
        return max_val,best_move
    else:
        min_val, best_move = float('inf'), None
        for i in range(9):
            if board[i]==' ':
                board[i]='X'
                val,_ = minimax(board, True)
                board[i]=' '
                if val<min_val: min_val,best_move = val,i
        return min_val,best_move

# Game loop
board = [' ']*9
print("Positions: 0-8")
while not check_winner(board):
    print_board(board)
    move = int(input("Your move (0-8): "))
    if board[move]!=' ':
        print("Invalid move! Try again."); continue
    board[move]='X'
    if check_winner(board): break
    _, comp_move = minimax(board, True)
    board[comp_move]='O'

print_board(board)
winner = check_winner(board)
print("Winner:", winner)

  
