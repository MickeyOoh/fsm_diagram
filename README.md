# FsmDiagram

[![Hex pm](https://img.shields.io/hexpm/v/fsm_diagram.svg)](https://hex.pm/packages/fsm_diagram)
[![Hex Docs](https://img.shields.io/badge/hex-docs-blue.svg)](https://hexdocs.pm/fsm_diagram/)

`FsmDiagram` is a State Machine Control library to embed sequences of operations.

## Feature

* This is not to change or control the state, rather to do sequential operations. 
* Sequential steps are implemented by calling state function.
* Transits states mostly by message events to receive inside.


## Usage

it starts according to `fsm_start()` to activate state machine task.

Sample state diagram:
```mermaid
stateDiagram-v2
[*] --> init()
init() --> ledoff() 
ledoff() --> ledon() : on
ledon() --> ledoff() : off
```

Sample codes:
```
defmodule FsmSample1 do
  @moduledoc """
  Sample of FsmDiagram for test
  """
  use FsmDiagram

  def start(fsm_id \\ __MODULE__) do
    fsm_start(fsm_id, :init, [0])
  end

  def init(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:init, self(), 0, 0})
    _init(argv)
  end
    defp _init(argv) do
      receive do
       {:state1, _from, _msg, _arg}  -> trans_state(__MODULE__, :state1, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _init(argv)
      end
    end

  def state1(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:state1, self(), 0, 0})
    _state1(argv)
  end
    defp _state1(argv) do
      receive do
       {:state2, _from, _msg, _arg}  -> trans_state(__MODULE__, :state2, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _state1(argv)
      end
    end

  def state2(argv) do
    pid = Process.whereis(:testpid)
    send(pid, {:state2, self(), 0, 0})
    _state2(argv)
  end
    defp _state2(argv) do
      receive do
       {:state1, _from, _msg, _arg}  -> trans_state(__MODULE__, :state1, [0])
       {:exit, _from, _msg, _arg}  -> func = get_elm(:func)
                                      {:error, func} 
        _ -> _state2(argv)
      end
    end
end
```

Each state function will be called by the task fsm_start() kickoff `Task.start()`.

## installing

```
def deps do
  [
    {:fsm_diagram, "~> 0.1.0"}
  ]
end
```

