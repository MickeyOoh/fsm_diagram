defmodule FsmDiagram do
  @moduledoc """
  Documentation for `FsmDiagram`.
  """

  defmacro __using__(_opts) do
    quote do
      import FsmDiagram.Fsmlib 
      require Logger

      @type fsm_id() :: term()

      #@doc false
      #@spec child_spec(fsm_id()) :: map()
      #def child_spec(fsm_id) do
      #  %{id: __MODULE__, 
      #    start: {__MODULE__, :start_link, [fsm_id]} }
      #end

      @doc false
      @spec fsm_start(fsm_id(), fun(), list()) :: {:ok, pid()}
      def fsm_start(fsm_id, func, argv) do
        pid = FsmDiagram.get_fsmpid(fsm_id)
        if is_pid(pid) do
          {:error, pid}
        else
          #{:ok, _pid} = Task.start(fn -> fsm_init(fsm_id, fnc, argv) end)
          func = Function.capture(__MODULE__, func, 1)
          {:ok, _pid} = Task.start(FsmDiagram, :fsm_init, [fsm_id, func, argv])
        end
      end
      #@doc false
      #@spec fsm_start_link(fsm_id(), fun(), list()) :: {:ok, pid()}
      #def fsm_start_link(fsm_id, fnc, argv) do
      #  {:ok, _pid} = Task.start_link(fn -> fsm_init(fsm_id, fnc, argv) end)
      #end
    end
  end
       
  @type fsm_id() :: term()
  require Logger

  @spec fsm_init(fsm_id(), fun(), any()) :: none()
  def fsm_init(fsm_id, func, argv) do
    Registry.register_name({FsmDiagram.Registry, fsm_id}, self())
    key = {fsm_id, :fsm}
    MemPool.cre_mpf({key, func, argv, 0})
    fsm_dispatch(fsm_id)
    # exit from this task, then delete :ets memory and register
    MemPool.delete(key)
    Registry.unregister_name({FsmDiagram.Registry, fsm_id})
    #Logger.debug("#{inspect fsm_id}: #{inspect func}(#{inspect argv})", fsm_diagram: true)
  end

  @spec fsm_dispatch(fsm_id()) :: :exit 
  def fsm_dispatch(fsm_id) do
    {_key, func, argv, _var} = get_fsm(fsm_id)

    result = func.(argv)
    case result do
      {:error, func} ->
                Logger.debug("fsm_dispatch exit at #{inspect func}")
                :exit
      _ -> fsm_dispatch(fsm_id)
    end
  end
  # public functions
  defdelegate get_fsmpid(fsmid), to: FsmDiagram.Fsmlib
  defdelegate get_fsm(fsmid), to: FsmDiagram.Fsmlib
  defdelegate get_elm(fsmid, kind), to: FsmDiagram.Fsmlib
  defdelegate fsm_table(), to: FsmDiagram.Fsmlib
end
